import Foundation
import Models
import Programming
import Testing

struct OwnerWorkoutTests {
  let engine: WorkoutEngine

  init() throws {
    engine = try .bundled()
  }

  /// `count` sessions in a row, two days apart.
  private func plans(
    in place: OwnerWorkout.Place,
    limitations: Limitations = OwnerWorkout.limitations,
    checkIn: CheckIn = .good,
    count: Int = 24
  ) throws -> [WorkoutPlan] {
    var history: [Workout] = []
    return try (0..<count).map { session in
      var request = WorkoutRequest.fixture(
        goal: .functionalFitness, days: 4, minutes: 45, checkIn: checkIn, history: history,
        now: .day(Double(session) * 2), seed: UInt64(session)
      )
      request.profile.limitations = limitations
      request.equipment = place.equipment
      let plan = try #require(engine.build(request) { Issue.record("\($0)") }.plan)
      history.append(plan.workout(at: request.now))
      return plan
    }
  }

  private func ids(_ blocks: [WorkoutBlock]) -> Set<Exercise.ID> {
    Set(blocks.flatMap(\.items).compactMap(\.exerciseID))
  }

  @Test(arguments: OwnerWorkout.all)
  func everyExerciseIsAllowed(workout: OwnerWorkout) throws {
    var request = WorkoutRequest.fixture()
    request.profile.limitations = OwnerWorkout.limitations
    request.equipment = workout.place.equipment
    let constraints = ExerciseConstraints(request: request, content: engine.content)
    for id in workout.strength + workout.conditioning {
      #expect(constraints.allows(try #require(engine.content.exercise(id))), "\(id)")
    }
  }

  /// At least two thirds of the conditioning and the strength pair turn up in one session or another.
  @Test(arguments: OwnerWorkout.all)
  func engineOffersTheLike(workout: OwnerWorkout) throws {
    let plans = try plans(in: workout.place, count: 48)
    let conditioning = plans.map { ids($0.blocks.filter { $0.category == .metcon }) }
    let strength = plans.map { ids($0.blocks.filter { $0.category == .strength }) }
    let wanted = Set(workout.conditioning)
    #expect(conditioning.contains { $0.intersection(wanted).count * 3 >= wanted.count * 2 })
    #expect(strength.contains { $0.intersection(workout.strength).count >= 2 })
  }

  @Test func equipmentOfTheGymIsUsedRegularly() throws {
    let sled = try plans(in: .sledGym).map { ids($0.blocks) }
    #expect(sled.count { $0.contains("sled_push_station") } >= 8)
    #expect(sled.count { !$0.isDisjoint(with: ["sandbag_to_shoulder", "sandbag_clean", "sandbag_front_squat"]) } >= 8)
    for place in OwnerWorkout.Place.allCases {
      #expect(try plans(in: place).count { ids($0.blocks).contains("farmers_carry") } >= 6, "\(place)")
    }
  }

  @Test(arguments: OwnerWorkout.Place.allCases)
  func strengthIsLoadedAndNamedHonestly(place: OwnerWorkout.Place) throws {
    for plan in try plans(in: place) {
      let block = try #require(plan.blocks.first)
      #expect(block.category == .strength)
      let first = try #require(block.items.first?.exerciseID.flatMap(engine.content.exercise))
      #expect(first.loadable, "\(first.id)")
      let used = try block.items.map { try #require($0.exerciseID.flatMap(engine.content.exercise)) }
      if block.name.localizedCaseInsensitiveContains("press") {
        #expect(used.contains { !$0.patterns.isDisjoint(with: [.pushHorizontal, .pushVertical]) }, "\(block.name)")
      }
    }
  }

  @Test(arguments: OwnerWorkout.Place.allCases)
  func overheadOnlyStillMeansNoPressingOrHanging(place: OwnerWorkout.Place) throws {
    for id in ids(try plans(in: place).flatMap(\.blocks)) {
      let exercise = try #require(engine.content.exercise(id))
      #expect(exercise.stress.isDisjoint(with: [.overheadPress, .hang]), "\(id)")
      #expect(!exercise.patterns.contains(.pushVertical), "\(id)")
    }
  }

  /// "Only overhead" is about the usual day; pain today takes everything off the shoulder.
  @Test func shoulderPainTodayIsStricterThanTheProfile() throws {
    let excluded = engine.content.excludedStress(for: [.shoulder])
    let plans = try plans(in: .sledGym, checkIn: CheckIn(feeling: .okay, pain: [.shoulder]), count: 8)
    for id in ids(plans.flatMap(\.blocks)) {
      #expect(try #require(engine.content.exercise(id)).stress.isDisjoint(with: excluded), "\(id)")
    }
  }

  @Test func conditioningOnMachinesIsCountedInCalories() throws {
    for block in try plans(in: .sledGym).flatMap(\.blocks) where block.category == .metcon {
      for item in block.items where ["row_erg", "ski_erg"].contains(item.exerciseID) {
        #expect(item.unit == .calories)
        #expect((5...60).contains(item.amount ?? 0), "\(item)")
      }
    }
  }

  /// With a barbell the main lift stays a barbell lift.
  @Test func supersetsDoNotReplaceTheBarbell() throws {
    let plan = try #require(engine.build(.fixture(goal: .functionalFitness, days: 4)).plan)
    #expect(plan.blocks.first?.templateID == "str_squat")
  }
}
