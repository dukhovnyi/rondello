import Foundation
import Models
@testable import PlanFeature
import TestSupport
import Testing

@MainActor
struct WorkoutTextTests {
  @Test(arguments: [
    (10, DoseUnit.reps, "10 reps"), (400, .meters, "400 m"), (12, .calories, "12 cal"),
    (45, .seconds, "45 s"), (90, .seconds, "90 s"), (240, .seconds, "4 min"), (125, .seconds, "2:05 min"),
  ])
  func dose(amount: Int, unit: DoseUnit, text: String) {
    #expect(WorkoutItem(name: "X", amount: amount, unit: unit).dose == text)
  }

  @Test func schemeDoseIsLeftToTheBlock() {
    #expect(WorkoutItem(name: "X", amount: nil, unit: .reps).dose.isEmpty)
  }

  @Test func instructions() throws {
    var block = try #require(WorkoutPlan.mock.blocks.first)
    #expect(block.instructions == "5 sets · rest 2 min")
    #expect(block.effort == "Effort up to 8 of 10: stop with about 2 reps left")
    block.format = .forTime
    block.scheme = [21, 15, 9]
    block.restSeconds = nil
    #expect(block.instructions == "21-15-9 reps of each, for time")
    block.format = .amrap
    #expect(block.instructions == "As many rounds as you can in 18 min")
  }

  @Test func shortDurationsCountAsAMinute() {
    #expect(Duration.seconds(5).minutesText == "1 min")
    #expect(Duration.seconds(52 * 60).minutesText == "52 min")
  }

  @Test func reactionMarkNeedsAnAnswer() {
    #expect(Workout.mock().reactionMark == nil)
    #expect(Workout.mock(review: WorkoutReview(note: "Good")).reactionMark == nil)
    #expect(Workout.mock(review: WorkoutReview(liked: true)).reactionMark != nil)
    #expect(Workout.mock(review: WorkoutReview(liked: false)).reactionMark != nil)
  }

  @Test func currentStepFollowsTheMarks() throws {
    var workout = Workout.mock()
    let parts = try #require(workout.plan).parts
    #expect(workout.currentStep == "Block 1 of \(parts.count) · Warm-up")
    workout.progress[0] = .done
    #expect(workout.currentStep == "Block 2 of \(parts.count) · \(parts[1].name)")
    for index in parts.indices { workout.progress[index] = .skipped }
    #expect(workout.currentStep == "No blocks left")
    workout.activity = .recoveryWalk(minutes: 20)
    #expect(workout.currentStep == "About 20 min, easy pace")
  }

  @Test func timeSummaryNeedsAnEnd() {
    #expect(Workout.mock().timeSummary == nil)
    #expect(Workout.mock(endedAt: .mockNow.addingTimeInterval(47 * 60)).timeSummary?.hasSuffix("· 47 min") == true)
  }
}
