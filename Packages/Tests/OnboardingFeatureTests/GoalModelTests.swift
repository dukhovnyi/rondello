import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import LoggerClient
import Models
@testable import OnboardingFeature
import TestSupport
import Testing
import UserClient

@MainActor
struct GoalModelTests {
  @Test func continueIsDisabledUntilAGoalIsPicked() {
    let model = GoalModel(profile: .empty)
    #expect(!model.canContinue)
    model.goalTapped(.hybrid)
    #expect(model.canContinue)
  }

  @Test func prefillsSavedGoal() {
    #expect(GoalModel(profile: TrainingProfile(goal: .fitnessRacing)).selected == .fitnessRacing)
  }

  @Test func continueSavesProfileThenReportsIt() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let reported = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      GoalModel(profile: .empty)
    }
    model.onContinue = { reported.setValue($0) }

    model.goalTapped(.functionalFitness)
    await model.continueButtonTapped()

    expectNoDifference(saved.value, TrainingProfile(goal: .functionalFitness))
    expectNoDifference(reported.value, saved.value)
    #expect(model.alert == nil)
  }

  @Test func saveFailureShowsAlertKeepsChoiceAndDoesNotContinue() async {
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      GoalModel(profile: .empty)
    }
    model.onContinue = { _ in Issue.record("must not continue") }

    model.goalTapped(.hybrid)
    await model.continueButtonTapped()

    #expect(model.alert == .saveFailed)
    #expect(model.selected == .hybrid)
    #expect(!model.isSaving)
  }

  @Test func retryFromAlertSavesAgain() async {
    let attempts = LockIsolated(0)
    let continued = LockIsolated(false)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in
        attempts.withValue { $0 += 1 }
        if attempts.value == 1 { throw DiskFull() }
      }
      $0.logger.log = { _ in }
    } operation: {
      GoalModel(profile: .empty)
    }
    model.onContinue = { _ in continued.setValue(true) }

    model.goalTapped(.hybrid)
    await model.continueButtonTapped()
    await model.alertButtonTapped(.retry)

    #expect(attempts.value == 2)
    #expect(continued.value)
    #expect(model.alert == nil)
  }

  @Test func cancelFromAlertDoesNotRetry() async {
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      GoalModel(profile: .empty)
    }
    model.goalTapped(.hybrid)
    await model.continueButtonTapped()
    await model.alertButtonTapped(nil)
    #expect(model.alert == nil)
  }
}

struct DiskFull: Error {}
