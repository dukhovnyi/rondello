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

@MainActor
struct CheckInModelTests {
  let sent = LockIsolated<[CheckIn]>([])

  private func model(
    session: CheckInModel.Session = .workout,
    _ override: (inout DependencyValues) -> Void = { _ in }
  ) -> CheckInModel {
    withDependencies {
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.gymClient.fetchGym = { _ in .mock() }
      $0.planClient.startWorkout = { [sent] _, _, checkIn in
        sent.withValue { $0.append(checkIn) }
        return .started(.mock())
      }
      override(&$0)
    } operation: {
      CheckInModel(gymID: Gym.mock().id, session: session)
    }
  }

  @Test func goodStartsAtOnce() async {
    let model = model()
    let started = LockIsolated<Workout?>(nil)
    model.onStarted = { started.setValue($0) }
    await model.feelingTapped(.good)
    #expect(sent.value == [.good])
    #expect(started.value == .mock())
  }

  @Test(arguments: [Feeling.okay, .notGreat])
  func otherAnswersAskWhatIsOff(feeling: Feeling) async {
    let model = model()
    model.onStarted = { _ in }
    await model.feelingTapped(feeling)
    #expect(model.step == .details)
    #expect(sent.value.isEmpty)

    model.symptomTapped(.tired)
    model.painTapped(.knee)
    model.painTapped(.hip)
    model.painTapped(.hip)
    await model.buildButtonTapped()
    #expect(sent.value == [CheckIn(feeling: feeling, symptoms: [.tired], pain: [.knee])])
  }

  @Test func goingBackToGoodForgetsTheDetails() async {
    let model = model()
    model.onStarted = { _ in }
    await model.feelingTapped(.okay)
    model.painTapped(.knee)
    model.warningSignTapped(.fever)
    model.backButtonTapped()
    #expect(model.step == .feeling)
    await model.feelingTapped(.good)
    #expect(sent.value == [.good])
  }

  @Test func warningSignStopsTrainingAndOffersNoWalk() async {
    let model = model()
    await model.feelingTapped(.notGreat)
    model.symptomTapped(.headache)
    model.warningSignTapped(.chestPain)
    await model.buildButtonTapped()
    #expect(model.step == .rest(.warningSign))
    await model.walkButtonTapped()
    #expect(sent.value.isEmpty)
    model.changeAnswerButtonTapped()
    #expect(model.step == .details)
  }

  @Test func headacheOffersAWalk() async {
    let walk = Workout.mock(activity: .recoveryWalk(minutes: 20))
    let model = model { $0.planClient.startRecoveryWalk = { _ in walk } }
    let started = LockIsolated<Workout?>(nil)
    model.onStarted = { started.setValue($0) }
    await model.feelingTapped(.okay)
    model.symptomTapped(.headache)
    await model.buildButtonTapped()
    #expect(model.step == .rest(.headache))
    await model.walkButtonTapped()
    #expect(started.value == walk)
  }

  @Test func secondWorkoutWarnsThenAsksTheUsualQuestions() async {
    let easy = Workout.mock(id: UUID(201))
    let model = model(session: .easyWorkout) { $0.planClient.startSecondWorkout = { _, _, _ in .started(easy) } }
    let started = LockIsolated<Workout?>(nil)
    model.onStarted = { started.setValue($0) }
    #expect(model.step == .trainAgain)
    model.trainAgainButtonTapped()
    #expect(model.step == .feeling)
    await model.feelingTapped(.good)
    #expect(started.value == easy)
    #expect(sent.value.isEmpty)
  }

  @Test func restingInsteadOfASecondWorkoutClosesTheSheet() {
    let model = model(session: .easyWorkout)
    let closed = LockIsolated(false)
    model.onClose = { closed.setValue(true) }
    model.restButtonTapped()
    #expect(closed.value)
  }

  @Test func secondWalkIsStoppedByAWarningSign() async {
    let answers = LockIsolated<[CheckIn]>([])
    let model = model(session: .walk) {
      $0.planClient.startRecoveryWalk = { checkIn in
        answers.withValue { $0.append(checkIn) }
        return .mock(activity: .recoveryWalk(minutes: 20))
      }
    }
    model.onStarted = { _ in }
    model.trainAgainButtonTapped()
    await model.feelingTapped(.okay)
    model.warningSignTapped(.dizziness)
    await model.buildButtonTapped()
    #expect(model.step == .rest(.warningSign))
    #expect(answers.value.isEmpty)

    model.changeAnswerButtonTapped()
    model.warningSignTapped(.dizziness)
    await model.buildButtonTapped()
    #expect(answers.value == [CheckIn(feeling: .okay)])
  }

  @Test func weeklyLimitIsExplained() async {
    let model = model { $0.planClient.startWorkout = { _, _, _ in .restAdvised(.weeklyLimit) } }
    await model.feelingTapped(.good)
    #expect(model.step == .rest(.weeklyLimit))
    let closed = LockIsolated(false)
    model.onClose = { closed.setValue(true) }
    model.restButtonTapped()
    #expect(closed.value)
  }

  @Test func failureKeepsTheAnswersAndCanBeRetried() async {
    struct DiskFull: Error {}
    let fails = LockIsolated(true)
    let model = model {
      $0.logger.log = { _ in }
      $0.planClient.startWorkout = { [sent] _, _, checkIn in
        if fails.value { throw DiskFull() }
        sent.withValue { $0.append(checkIn) }
        return .started(.mock())
      }
    }
    model.onStarted = { _ in }
    await model.feelingTapped(.okay)
    model.painTapped(.wrist)
    await model.buildButtonTapped()
    #expect(model.alert == .startFailed(retry: .retryStart))
    fails.setValue(false)
    await model.alertButtonTapped(.retryStart)
    #expect(sent.value == [CheckIn(feeling: .okay, pain: [.wrist])])
  }

  @Test func anotherStartOrADeletedGymReloadsToday() async {
    let reloads = LockIsolated(0)
    let used = model { $0.planClient.startWorkout = { _, _, _ in throw PlanClientError.alreadyStarted } }
    let deleted = model { $0.gymClient.fetchGym = { _ in nil } }
    for model in [used, deleted] {
      model.onOutdated = { reloads.withValue { $0 += 1 } }
      await model.feelingTapped(.good)
    }
    #expect(reloads.value == 2)
  }

  /// The equipment is read at the start, not when Today was loaded.
  @Test func usesTheGymAsItIsNow() async {
    let equipment = LockIsolated<Set<Equipment>>([])
    let model = model {
      $0.gymClient.fetchGym = { _ in .mock(equipment: [.rower]) }
      $0.planClient.startWorkout = { _, gym, _ in
        equipment.setValue(gym.equipment)
        return .started(.mock())
      }
    }
    model.onStarted = { _ in }
    await model.feelingTapped(.good)
    #expect(equipment.value == [.rower])
  }
}
