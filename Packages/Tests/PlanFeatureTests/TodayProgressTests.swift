import CustomDump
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

private struct SaveFailed: Error {}
private let noon = Date.mockNow.addingTimeInterval(12 * 3600)

/// Marking the parts of a running workout.
@MainActor
@Suite(.dependencies {
  $0.date.now = noon
  $0.calendar = .utc
  $0.logger.log = { _ in }
  $0.gymClient.lastChosenGymID = { Gym.mock().id }
  $0.gymClient.fetchGym = { _ in .mock() }
  $0.userClient.fetchUser = { .mock }
  $0.userClient.fetchTrainingProfile = { .mock }
})
struct TodayProgressTests {
  /// What the device holds.
  let stored = LockIsolated<Workout?>(.mock(startedAt: noon))
  let saves = LockIsolated<[WorkoutProgress]>([])
  let failsToSave = LockIsolated(false)

  private func today() async -> TodayModel {
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { [stored] in stored.value }
      $0.planClient.saveProgress = { [stored, saves, failsToSave] _, progress in
        if failsToSave.value { throw SaveFailed() }
        saves.withValue { $0.append(progress) }
        stored.withValue { $0?.progress = progress }
      }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    return model
  }

  private func marks(_ model: TodayModel) -> [Int: WorkoutProgress.Mark]? { model.latestWorkout?.progress.marks }

  @Test func everyTapIsSavedAtOnce() async {
    let model = await today()
    await model.partDoneToggled(0)
    await model.skipPartButtonTapped(1)
    expectNoDifference(saves.value.map(\.marks), [[0: .done], [0: .done, 1: .skipped]])
  }

  @Test func marksAreThereAfterTheAppWasClosed() async {
    let model = await today()
    await model.partDoneToggled(0)
    let reopened = await today()
    #expect(marks(reopened) == [0: .done])
  }

  @Test func doneCanBeUndoneAndSkippedResumed() async {
    let model = await today()
    await model.partDoneToggled(0)
    await model.partDoneToggled(0)
    #expect(marks(model) == [:])
    await model.skipPartButtonTapped(0)
    await model.skippedPartTapped(0)
    #expect(marks(model) == [:])
    await model.skipPartButtonTapped(0)
    await model.partDoneToggled(0)
    #expect(marks(model) == [0: .done])
  }

  @Test func failedSaveKeepsTheMarkAndCanBeRetried() async {
    let model = await today()
    failsToSave.setValue(true)
    await model.partDoneToggled(0)
    #expect(model.progressSaveFailed)
    #expect(marks(model) == [0: .done])

    await model.refresh()
    #expect(marks(model) == [0: .done])
    #expect(model.progressSaveFailed)

    failsToSave.setValue(false)
    await model.retrySavingProgressButtonTapped()
    #expect(!model.progressSaveFailed)
    #expect(stored.value?.progress.marks == [0: .done])
  }

  @Test(.timeLimit(.minutes(1))) func quickTapsEndWithTheLastOne() async {
    let started = AsyncStream.makeStream(of: Void.self)
    let gate = AsyncStream.makeStream(of: Void.self)
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { [stored] in stored.value }
      $0.planClient.saveProgress = { [saves] _, progress in
        let isFirst = saves.withValue { $0.append(progress); return $0.count == 1 }
        guard isFirst else { return }
        started.continuation.yield()
        for await _ in gate.stream { break }
      }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    let first = Task { await model.partDoneToggled(0) }
    for await _ in started.stream { break }
    // The first save is still running: these return at once and are picked up by it.
    await model.partDoneToggled(1)
    await model.partDoneToggled(0)
    gate.continuation.yield()
    await first.value
    expectNoDifference(saves.value.map(\.marks), [[0: .done], [1: .done]])
  }

  @Test func finishTakesUnsavedMarksWithIt() async throws {
    let finished = LockIsolated<Workout?>(nil)
    let model = withDependencies {
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { [stored] in stored.value }
      $0.planClient.saveProgress = { _, _ in throw SaveFailed() }
      $0.planClient.finishWorkout = { workout, endedAt in
        var copy = workout
        copy.endedAt = endedAt
        finished.withValue { [copy] in $0 = copy }
        return copy
      }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    await model.partDoneToggled(0)
    model.finishWorkoutButtonTapped()
    await model.destination?.finish?.finishButtonTapped()
    #expect(finished.value?.progress.marks == [0: .done])
    #expect(model.content.is(\.done))
    #expect(!model.progressSaveFailed)
  }

  @Test func nothingToMarkInAWalkOrAFinishedWorkout() async {
    stored.setValue(.mock(activity: .recoveryWalk(minutes: 20), startedAt: noon))
    await today().partDoneToggled(0)
    stored.setValue(.mock(startedAt: noon, endedAt: noon))
    await today().partDoneToggled(0)
    #expect(saves.value.isEmpty)
  }

  @Test func partsAreWarmUpBlocksCoolDown() {
    let plan = WorkoutPlan.mock
    #expect(plan.parts == [.warmUp(plan.warmUp)] + plan.blocks.map(WorkoutPart.block) + [.coolDown(plan.coolDown)])
  }
}
