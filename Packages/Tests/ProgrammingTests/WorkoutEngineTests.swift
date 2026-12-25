import Foundation
import Models
import Programming
import Testing

struct WorkoutEngineTests {
  let engine: WorkoutEngine

  init() throws {
    engine = try .bundled()
  }

  /// Every offered goal, schedule and gym, several sessions in a row, with rotating limitations and levels.
  @Test(arguments: TrainingGoal.allCases, TrainingSchedule.daysPerWeekOptions)
  func everyScheduleAndGymGetsValidWorkouts(goal: TrainingGoal, days: Int) {
    var seed: UInt64 = 0
    for minutes in TrainingSchedule.sessionMinutesOptions {
      for gym in GymTemplate.choices + [.empty] {
        var history: [Workout] = []
        for session in 0..<6 {
          seed += 1
          let area = BodyArea.allCases[Int(seed) % BodyArea.allCases.count]
          let request = WorkoutRequest.fixture(
            goal: goal,
            experience: ExperienceLevel.allCases[Int(seed) % 3],
            days: days,
            minutes: minutes,
            limitations: seed.isMultiple(of: 2) ? [area] : [],
            gym: gym,
            history: history,
            now: .day(Double(session) * 2),
            seed: seed
          )
          let context: Comment = "\(goal) \(days)d \(minutes)min \(gym) session \(session) seed \(seed)"
          let outcome = engine.build(request) { Issue.record("\($0) in \(context)") }
          guard let plan = outcome.plan else {
            Issue.record("No workout: \(context)")
            return
          }
          #expect(plan.mode == .standard, context)
          #expect(plan.minutes >= minutes * 6 / 10, context)
          history.append(plan.workout(at: request.now))
        }
      }
    }
  }

  @Test(arguments: BodyArea.allCases, GymTemplate.choices + [.empty])
  func painNeverMeetsExcludedStress(area: BodyArea, gym: GymTemplate) throws {
    let excluded = engine.content.excludedStress(for: [area])
    var history: [Workout] = []
    for session in 0..<4 {
      let request = WorkoutRequest.fixture(
        gym: gym,
        checkIn: CheckIn(feeling: .okay, pain: [area]),
        history: history,
        now: .day(Double(session) * 2),
        seed: UInt64(session)
      )
      let plan = try #require(engine.build(request) { Issue.record("\($0)") }.plan)
      for id in (plan.blocks.flatMap(\.items) + plan.warmUp.items).compactMap(\.exerciseID) {
        let exercise = try #require(engine.content.exercise(id))
        #expect(exercise.stress.isDisjoint(with: excluded), "\(id)")
      }
      history.append(plan.workout(at: request.now))
    }
  }

  /// Exercises that load the knee without jumping were once missing from the data.
  @Test func kneePainLeavesNoSquatsOrLunges() throws {
    for seed in 0..<20 {
      let request = WorkoutRequest.fixture(checkIn: CheckIn(feeling: .okay, pain: [.knee]), seed: UInt64(seed))
      let plan = try #require(engine.build(request).plan)
      for id in plan.blocks.flatMap(\.items).compactMap(\.exerciseID) {
        let patterns = try #require(engine.content.exercise(id)).patterns
        #expect(patterns.isDisjoint(with: [.squat, .lunge, .jump]), "\(id)")
      }
      // The squat day becomes a hinge day and is not called a squat day any more.
      let first = try #require(plan.blocks.first)
      let lift = try #require(first.items.first?.exerciseID.flatMap(engine.content.exercise))
      #expect(lift.patterns.contains(.hinge))
      #expect(first.name == "Strength")
      #expect(!plan.title.contains("Legs"))
    }
  }

  @Test func allLimitationsAtOnceStillGetAWorkout() throws {
    for feeling in Feeling.allCases {
      let request = WorkoutRequest.fixture(
        limitations: Set(BodyArea.allCases), gym: .empty, checkIn: CheckIn(feeling: feeling)
      )
      let plan = try #require(engine.build(request) { Issue.record("\($0)") }.plan)
      #expect(!plan.blocks.isEmpty)
    }
  }

  @Test func sameInputsGiveTheSameWorkout() {
    #expect(engine.build(.fixture(seed: 42)) == engine.build(.fixture(seed: 42)))
    let variants = Set((0..<10).map { engine.build(.fixture(seed: $0)) })
    #expect(variants.count > 1)
  }

  // MARK: Check-in

  @Test func warningSignsAndHeadacheNeverGiveAWorkout() {
    for sign in WarningSign.allCases {
      let checkIn = CheckIn(feeling: .okay, symptoms: [.headache], warningSigns: [sign])
      #expect(engine.build(.fixture(checkIn: checkIn)) == .rest(.warningSign))
    }
    #expect(engine.build(.fixture(checkIn: CheckIn(feeling: .okay, symptoms: [.headache]))) == .rest(.headache))
  }

  @Test func feelingWorseNeverMakesItLongerOrHarder() throws {
    for goal in TrainingGoal.allCases {
      let plans = try [Feeling.good, .okay, .notGreat].map { feeling in
        try #require(engine.build(.fixture(goal: goal, checkIn: CheckIn(feeling: feeling))).plan)
      }
      #expect(plans[0].minutes >= plans[1].minutes && plans[1].minutes >= plans[2].minutes)
      let caps = try plans.map { try #require($0.blocks.map(\.rpeCap).max()) }
      #expect(caps[0] > caps[1] && caps[1] > caps[2])
    }
  }

  @Test func notGreatIsShortAndDoesNotMoveTheQueue() throws {
    let plan = try #require(engine.build(.fixture(checkIn: CheckIn(feeling: .notGreat))).plan)
    #expect(plan.mode == .light)
    #expect(plan.position == nil)
    #expect(plan.minutes <= 30)

    let first = engine.preview(profile: WorkoutRequest.fixture().profile, equipment: GymTemplate.raceReady.equipment, history: [], now: .day(1))
    let after = engine.preview(
      profile: WorkoutRequest.fixture().profile, equipment: GymTemplate.raceReady.equipment, history: [plan.workout(at: .day(0))], now: .day(1)
    )
    #expect(first == after)
  }

  // MARK: Queue

  @Test func sessionsFollowEachOtherAndWrapAround() throws {
    var history: [Workout] = []
    var indices: [Int] = []
    for session in 0..<4 {
      let now = Date.day(Double(session) * 3)
      let plan = try #require(engine.build(.fixture(days: 3, history: history, now: now)).plan)
      indices.append(try #require(plan.position?.index))
      history.append(plan.workout(at: now))
    }
    #expect(indices == [0, 1, 2, 0])
  }

  @Test func recoveryWalkDoesNotMoveTheQueue() throws {
    let plan = try #require(engine.build(.fixture()).plan)
    let walk = Workout(
      id: Workout.ID(UUID()), activity: .recoveryWalk(minutes: 20), checkIn: .good, startedAt: .day(1)
    )
    let next = engine.build(.fixture(history: [plan.workout(at: .day(0)), walk], now: .day(2)))
    #expect(next.plan?.position?.index == 1)
  }

  @Test func previewMatchesWhatIsBuilt() throws {
    let request = WorkoutRequest.fixture(goal: .fitnessRacing, days: 5, minutes: 75)
    let preview = engine.preview(
      profile: request.profile, equipment: request.equipment, history: [], now: request.now
    )
    let plan = try #require(engine.build(request).plan)
    #expect(preview.title == plan.title)
    #expect(preview.minutes == plan.minutes)
    #expect(preview.blocks.map(\.name) == plan.blocks.map(\.name))
  }

  // MARK: Fallback

  @Test func invalidWorkoutIsReportedAndReplacedByAnEasyOne() throws {
    // Content whose limits contradict each other cannot be satisfied: a session longer than the user has.
    var request = WorkoutRequest.fixture()
    request.profile.schedule.sessionMinutes = 5
    var reported: [WorkoutViolation] = []
    let plan = try #require(engine.build(request) { reported = $0 }.plan)
    #expect(!reported.isEmpty)
    #expect(plan.mode == .light)
    #expect(plan.blocks.flatMap(\.items).compactMap(\.exerciseID).allSatisfy {
      engine.content.exercise($0)?.requiresAnyOf.isEmpty == true
    })
  }
}
