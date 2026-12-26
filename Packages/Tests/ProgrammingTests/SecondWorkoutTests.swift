import Foundation
import Models
import Programming
import Testing

/// A second workout on the same day.
struct SecondWorkoutTests {
  let engine: WorkoutEngine

  init() throws {
    engine = try .bundled()
  }

  @Test(arguments: TrainingGoal.allCases, [Feeling.good, .okay, .notGreat])
  func isShortLightAndValidInEveryGym(goal: TrainingGoal, feeling: Feeling) throws {
    for gym in GymTemplate.choices + [.empty] {
      let first = try #require(engine.build(.fixture(goal: goal, gym: gym)).plan).workout(at: .day(0))
      var request = WorkoutRequest.fixture(
        goal: goal, gym: gym, checkIn: CheckIn(feeling: feeling), history: [first], now: .day(0.25)
      )
      request.earlierToday = first
      let plan = try #require(engine.build(request) { Issue.record("\(gym): \($0)") }.plan)
      #expect(plan.mode == .light)
      #expect(plan.position == nil)
      // The warning promises "about 25 min, light effort".
      #expect(plan.minutes == 25, "\(gym)")
      #expect(plan.blocks.allSatisfy { $0.rpeCap <= 4 }, "\(gym)")
    }
  }

  @Test func warningSignsAndHeadacheStillStopIt() throws {
    let first = try #require(engine.build(.fixture()).plan).workout(at: .day(0))
    for (checkIn, reason) in [
      (CheckIn(feeling: .okay, warningSigns: [.dizziness]), RestReason.warningSign),
      (CheckIn(feeling: .okay, symptoms: [.headache]), .headache),
    ] {
      var request = WorkoutRequest.fixture(checkIn: checkIn, history: [first], now: .day(0.25))
      request.earlierToday = first
      #expect(engine.build(request) == .rest(reason))
    }
  }

  @Test func returnModeHasNoSecondWorkout() throws {
    var request = WorkoutRequest.fixture(breakLength: .overTwoYears)
    let first = try #require(engine.build(request).plan)
    #expect(first.mode == .returning)
    request.history = [first.workout(at: .day(0))]
    request.earlierToday = request.history.first
    request.now = .day(0.25)
    #expect(engine.build(request) == .rest(.easingBackIn))
  }

  /// Return mode ends with the workout done this morning: the day still has no second one.
  @Test func lastReturnWorkoutCountsToo() throws {
    var first = try #require(engine.build(.fixture()).plan)
    first.mode = .returning
    var request = WorkoutRequest.fixture(now: .day(0.25))
    request.earlierToday = first.workout(at: .day(0))
    #expect(engine.build(request) == .rest(.easingBackIn))
  }
}
