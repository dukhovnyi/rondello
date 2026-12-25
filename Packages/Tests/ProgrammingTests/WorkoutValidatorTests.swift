import Foundation
import Models
import Programming
import Testing

struct WorkoutValidatorTests {
  let engine: WorkoutEngine
  let validator: WorkoutValidator

  init() throws {
    engine = try .bundled()
    validator = WorkoutValidator(content: engine.content)
  }

  @Test func acceptsABuiltWorkout() throws {
    #expect(try violations { _ in }.isEmpty)
  }

  @Test func rejectsAnUnknownExercise() throws {
    #expect(try violations { $0.blocks[0].items[0].exerciseID = "made_up" }.contains(.unknownExercise("Back squat")))
  }

  @Test func rejectsMissingEquipment() throws {
    #expect(try violations(checkedIn: .fixture(gym: .empty)) { _ in }.contains(.forbiddenExercise("back_squat")))
  }

  @Test func rejectsALimitationAndTodaysPain() throws {
    #expect(try violations(checkedIn: .fixture(limitations: [.lowerBack])) { _ in }.contains(.forbiddenExercise("back_squat")))
    let pain = CheckIn(feeling: .okay, pain: [.knee])
    #expect(try violations(checkedIn: .fixture(checkIn: pain)) { _ in }.contains(.forbiddenExercise("back_squat")))
  }

  @Test func rejectsTooManyRounds() throws {
    #expect(try violations { $0.blocks[0].rounds = 6 }.contains(.tooManyRounds("str_squat")))
  }

  @Test(arguments: [0, -1, 100_000, nil])
  func rejectsAnImpossibleDose(amount: Int?) throws {
    #expect(try violations { $0.blocks[0].items[0].amount = amount }.contains(.invalidDose("back_squat")))
  }

  @Test func rejectsHigherEffort() throws {
    #expect(try violations { $0.blocks[0].rpeCap = 9 }.contains(.rpeTooHigh("str_squat")))
  }

  @Test func rejectsAWorkoutLongerThanTheUserHas() throws {
    #expect(try violations { $0.blocks[0].minutes = 90 }.contains { if case .tooLong = $0 { true } else { false } })
  }

  @Test func rejectsAnEmptyMainPart() throws {
    #expect(try violations { $0.blocks = [] }.contains(.noMainPart))
  }

  @Test func rejectsABannedFormatInTheFirstReturnWeek() throws {
    let returning = WorkoutRequest.fixture(breakLength: .overTwoYears)
    #expect(try violations(checkedIn: returning) { $0.blocks[0].format = .amrap }.contains(.forbiddenFormat(.amrap)))
  }

  @Test func rejectsADrillThatLoadsWhatHurts() throws {
    let knee = WorkoutRequest.fixture(checkIn: CheckIn(feeling: .okay, pain: [.knee]))
    let stretch = WorkoutItem(name: "Standing quad stretch", amount: 60, unit: .seconds)
    #expect(try violations(checkedIn: knee) { $0.coolDown.items = [stretch] }.contains(.forbiddenDrill(stretch.name)))
  }

  /// Builds a normal workout, changes it, and checks it against a request.
  private func violations(
    checkedIn request: WorkoutRequest = .fixture(),
    change: (inout WorkoutPlan) -> Void
  ) throws -> [WorkoutViolation] {
    var plan = try #require(engine.build(.fixture()).plan)
    try #require(plan.blocks.first?.items.first?.exerciseID == "back_squat")
    change(&plan)
    return validator.violations(in: plan, for: request)
  }
}
