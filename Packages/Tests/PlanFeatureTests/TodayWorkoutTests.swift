import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import LoggerClient
import Models
import PlanClient
import PlanFeature
import TestSupport
import Testing
import UserClient

private let noon = Date.mockNow.addingTimeInterval(12 * 3600)

/// The day on Today: ready, in progress, done.
@MainActor
@Suite(.dependencies {
  $0.date.now = noon
  $0.calendar = .utc
  $0.gymClient.lastChosenGymID = { Gym.mock().id }
  $0.gymClient.fetchGym = { _ in .mock() }
  $0.userClient.fetchUser = { .mock }
  $0.userClient.fetchTrainingProfile = { .mock }
})
struct TodayWorkoutTests {
  private func today(latest: Workout?, now: Date = noon) async -> TodayModel {
    // The suite's date wins over one set only while the model is created, so refresh runs inside too.
    await withDependencies {
      $0.date.now = now
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { latest }
    } operation: {
      let model = TodayModel()
      await model.refresh()
      return model
    }
  }

  @Test func openWorkoutIsActiveWithoutAGymSwitcher() async {
    let workout = Workout.mock(startedAt: noon.addingTimeInterval(-3600))
    let model = await today(latest: workout)
    #expect(model.content == .active(workout))
    #expect(!model.showsGymSwitcher)
    #expect(!model.canCancelStart)
  }

  @Test func finishedWorkoutIsDoneAndCanBeRated() async {
    let workout = Workout.mock(startedAt: noon.addingTimeInterval(-3600), endedAt: noon)
    let model = await today(latest: workout)
    #expect(model.content == .done(workout))
    #expect(model.review?.workoutID == workout.id)
  }

  @Test func finishedWalkIsNotRated() async {
    let model = await today(latest: .mock(activity: .recoveryWalk(minutes: 20), startedAt: noon, endedAt: noon))
    #expect(model.content.is(\.done))
    #expect(model.review == nil)
  }

  @Test func yesterdaysUnfinishedWorkoutIsMentionedAndTheNextOneIsReady() async {
    let workout = Workout.mock(startedAt: noon.addingTimeInterval(-86_400))
    #expect(await today(latest: workout).content == .ready(.mock, previous: workout))
    var finished = workout
    finished.endedAt = noon.addingTimeInterval(-80_000)
    #expect(await today(latest: finished).content == .ready(.mock, previous: nil))
  }

  @Test func lateWorkoutIsStillActiveAfterMidnight() async {
    let workout = Workout.mock(startedAt: .mockNow.addingTimeInterval(-3600))
    #expect(await today(latest: workout, now: .mockNow.addingTimeInterval(3600)).content == .active(workout))
  }

  @Test func refreshKeepsTheReviewBeingTyped() async {
    let model = await today(latest: .mock(startedAt: noon, endedAt: noon))
    model.review?.note = "Half a sent"
    await model.refresh()
    #expect(model.review?.note == "Half a sent")
  }

  @Test func startingShowsTheWorkout() async throws {
    let started = Workout.mock(startedAt: noon)
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { nil }
      $0.planClient.startWorkout = { _, _, _ in .started(started) }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    model.startWorkoutButtonTapped()
    let checkIn = try #require(model.destination?.checkIn)
    await checkIn.feelingTapped(.good)
    #expect(model.destination == nil)
    #expect(model.content == .active(started))
    #expect(model.canCancelStart)
  }

  @Test func finishingShowsTheDoneState() async throws {
    let workout = Workout.mock(startedAt: noon.addingTimeInterval(-3000))
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { workout }
      $0.planClient.finishWorkout = { _, endedAt in
        var finished = workout
        finished.endedAt = endedAt
        return finished
      }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    model.finishWorkoutButtonTapped()
    let finish = try #require(model.destination?.finish)
    #expect(finish.duration == .seconds(3000))
    await finish.finishButtonTapped()
    #expect(model.destination == nil)
    #expect(model.content.is(\.done))
    #expect(model.latestWorkout?.endedAt == noon)
  }

  @Test func keepTrainingClosesTheSheetOnly() async throws {
    let workout = Workout.mock(startedAt: noon)
    let model = await today(latest: workout)
    model.finishWorkoutButtonTapped()
    try #require(model.destination?.finish).keepTrainingButtonTapped()
    #expect(model.destination == nil)
    #expect(model.content == .active(workout))
  }

  @Test(arguments: [nil, noon]) func aCardShowsHowToDoItsExercises(endedAt: Date?) async throws {
    let workout = Workout.mock(startedAt: noon, endedAt: endedAt)
    let model = await today(latest: workout)
    let part = WorkoutPart.block(try #require(workout.plan?.blocks.first))
    model.workoutPartTapped(part)
    let details = try #require(model.destination?.part)
    #expect(details.part == part)
    details.doneButtonTapped()
    #expect(model.destination == nil)
  }

  @Test func finishingAClosedWorkoutReloadsToday() async throws {
    let workout = Workout.mock(startedAt: noon)
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { workout }
      $0.planClient.finishWorkout = { _, _ in throw PlanClientError.closed }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    model.finishWorkoutButtonTapped()
    await withDependencies { $0.date.now = noon.addingTimeInterval(86_400) } operation: {
      await model.destination?.finish?.finishButtonTapped()
    }
    #expect(model.destination == nil)
    #expect(model.content == .ready(.mock, previous: workout))
  }

  @Test func cancellingTheStartAsksFirst() async {
    let latest = LockIsolated<Workout?>(.mock(startedAt: noon))
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { latest.value }
      $0.planClient.cancelWorkout = { _ in latest.setValue(nil) }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    model.cancelStartButtonTapped()
    #expect(model.alert == .confirmCancelStart)
    #expect(latest.value != nil)
    await model.alertButtonTapped(.cancelStart)
    #expect(model.content == .ready(.mock, previous: nil))
  }

  @Test func cancellingTooLateSaysSo() async {
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { .mock(startedAt: noon) }
      $0.planClient.cancelWorkout = { _ in throw PlanClientError.closed }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    await model.alertButtonTapped(.cancelStart)
    #expect(model.alert == .cancelStartTooLate)
    #expect(model.content.is(\.active))
  }
}
