import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import Models
import PlanClient
import PlanFeature
import TestSupport
import Testing
import UserClient

private let noon = Date.mockNow.addingTimeInterval(12 * 3600)

/// The day on Today after its first session.
@MainActor
@Suite(.dependencies {
  $0.date.now = noon
  $0.calendar = .utc
  $0.gymClient.lastChosenGymID = { Gym.mock().id }
  $0.gymClient.fetchGym = { _ in .mock() }
  $0.userClient.fetchUser = { .mock }
  $0.userClient.fetchTrainingProfile = { .mock }
})
struct TodaySecondWorkoutTests {
  let first = Workout.mock(startedAt: noon.addingTimeInterval(-7200), endedAt: noon.addingTimeInterval(-3600))
  let second = Workout.mock(id: UUID(201), startedAt: noon)

  private func today(
    latest: Workout,
    earlier: Workout? = nil,
    _ override: (inout DependencyValues) -> Void = { _ in }
  ) async -> TodayModel {
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.latestWorkout = { latest }
      $0.planClient.earlierSession = { _ in earlier }
      override(&$0)
    } operation: {
      TodayModel()
    }
    await model.refresh()
    return model
  }

  @Test func secondWorkoutKeepsTheFirstWithItsReview() async throws {
    let model = await today(latest: first) {
      $0.planClient.startSecondWorkout = { [second] _, _, _ in .started(second) }
      $0.planClient.finishWorkout = { workout, endedAt in
        var finished = workout
        finished.endedAt = endedAt
        return finished
      }
    }
    #expect(model.canTrainAgain)
    #expect(model.showsGymSwitcher)
    model.review?.note = "Good pace"

    model.trainAgainButtonTapped()
    let checkIn = try #require(model.destination?.checkIn)
    #expect(checkIn.session == .easyWorkout)
    checkIn.trainAgainButtonTapped()
    await checkIn.feelingTapped(.good)
    #expect(model.content == .active(second))
    #expect(model.earlierSession?.review?.note == "Good pace")
    #expect(!model.canTrainAgain)

    model.finishWorkoutButtonTapped()
    await model.destination?.finish?.finishButtonTapped()
    #expect(model.content.is(\.done))
    #expect(model.earlierSession?.id == first.id)
    #expect(model.review?.workoutID == second.id)
    #expect(!model.canTrainAgain)
  }

  @Test func thirdSessionIsNotOffered() async {
    var finished = second
    finished.endedAt = noon
    let model = await today(latest: finished, earlier: first)
    #expect(!model.canTrainAgain)
    #expect(!model.showsGymSwitcher)
    model.trainAgainButtonTapped()
    #expect(model.destination == nil)
  }

  @Test func returnModeOffersOnlyAWalk() async throws {
    var plan = WorkoutPlan.mock
    plan.mode = .returning
    let returning = Workout.mock(activity: .training(plan), startedAt: noon.addingTimeInterval(-3600), endedAt: noon)
    let model = await today(latest: returning)
    model.trainAgainButtonTapped()
    #expect(try #require(model.destination?.checkIn).session == .walk)
  }

  @Test func workoutBeforeAWalkCanStillBeRated() async {
    let walk = Workout.mock(
      id: UUID(202), activity: .recoveryWalk(minutes: 20), startedAt: noon.addingTimeInterval(-1200), endedAt: noon
    )
    let model = await today(latest: walk, earlier: first)
    #expect(model.review?.workoutID == first.id)
  }

  @Test func openedWorkoutHasTheReviewBeingTyped() async {
    let model = await today(latest: first)
    let opened = LockIsolated<Workout?>(nil)
    model.onWorkout = { opened.setValue($0) }
    model.review?.note = "Half a sent"
    model.doneSessionTapped(first)
    #expect(opened.value?.review?.note == "Half a sent")
  }
}
