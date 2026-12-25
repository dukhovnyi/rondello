@testable import AppFeature
import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import GymsFeature
import LoggerClient
import Models
import OnboardingFeature
import SwiftUINavigation
import TestSupport
import Testing
import UserClient

@MainActor
@Suite(.dependencies {
  $0.date.now = .mockNow
  $0.uuid = .incrementing
})
struct OnboardingCoordinatorTests {
  @Test func freshOnboardingStartsAtWelcome() {
    let coordinator = OnboardingCoordinator(user: .mock, progress: .notStarted, profile: .empty, gym: nil)
    #expect(coordinator.path.isEmpty)
  }

  @Test func welcomeThenIntroLeadsToGoal() throws {
    let coordinator = OnboardingCoordinator(user: .mock, progress: .notStarted, profile: .empty, gym: nil)

    coordinator.welcome.getStartedButtonTapped()
    let intro = try #require(coordinator.path.last?.intro)
    intro.continueButtonTapped()
    intro.continueButtonTapped()

    #expect(coordinator.path.count == 2)
    #expect(coordinator.path.last?.is(\.goal) == true)
  }

  @Test func answeringGoalSavesMarksStepAndPushesStartingPoint() async throws {
    let completed = LockIsolated<[OnboardingStep]>([])
    let coordinator = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in }
      $0.userClient.completeOnboardingStep = { step in
        completed.withValue { $0.append(step) }
        return OnboardingProgress(completedSteps: Set(completed.value))
      }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: .notStarted, profile: .empty, gym: nil)
    }
    coordinator.welcome.getStartedButtonTapped()
    try #require(coordinator.path.last?.intro).onContinue()

    let goal = try #require(coordinator.path.last?.goal)
    goal.goalTapped(.hybrid)
    await goal.continueButtonTapped()

    #expect(completed.value == [.goal])
    #expect(coordinator.profile.goal == .hybrid)
    let startingPoint = try #require(coordinator.path.last?.startingPoint)
    #expect(startingPoint.experience == nil)
  }

  @Test func resumesAtFirstUnfinishedStepWithEarlierScreensBehind() {
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule])
    let coordinator = OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)

    #expect(coordinator.path.compactMap(\.step) == [.goal, .startingPoint, .schedule, .limitations])
    #expect(coordinator.path.first?.goal?.selected == .hybrid)
  }

  @Test func resumeAfterGymNeedsTheGymForTheChecklist() {
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations, .gym])

    let withGym = OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: .mock())
    #expect(withGym.path.last?.step == OnboardingStep.equipment)

    let withoutGym = OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    #expect(withoutGym.path.last?.step == OnboardingStep.gym)
  }

  @Test func allStepsDoneButNotFinishedResumesAtLastStep() {
    let progress = OnboardingProgress(completedSteps: Set(OnboardingStep.allCases))
    let coordinator = OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: .mock())
    #expect(coordinator.path.last?.step == OnboardingStep.baselineTests)
  }

  @Test func backPopsOneScreen() {
    let progress = OnboardingProgress(completedSteps: [.goal])
    let coordinator = OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    #expect(coordinator.path.count == 2)
    coordinator.backButtonTapped()
    #expect(coordinator.path.compactMap(\.step) == [.goal])
  }

  @Test func newGymBecomesHomeGymAndOpensChecklist() async throws {
    let updatedUser = LockIsolated<UserProfile?>(nil)
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations])
    let coordinator = withDependencies {
      $0.gymClient.saveGym = { $0 }
      $0.userClient.updateUser = { user in
        updatedUser.setValue(user)
        return user
      }
      $0.userClient.completeOnboardingStep = { _ in .notStarted }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    }

    let addGym = try #require(coordinator.path.last?.addGym)
    addGym.name = "Box Poblenou"
    await addGym.continueButtonTapped()

    let gym = try #require(coordinator.gym)
    #expect(updatedUser.value?.homeGymID == gym.id)
    let checklist = try #require(coordinator.path.last?.equipment)
    #expect(checklist.gym == gym)
  }

  @Test func homeGymFailureIsLoggedButOnboardingContinues() async throws {
    let logs = LockIsolated<[LogEntry]>([])
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations])
    let coordinator = withDependencies {
      $0.gymClient.saveGym = { $0 }
      $0.userClient.updateUser = { _ in throw DiskFull() }
      $0.userClient.completeOnboardingStep = { _ in .notStarted }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    }

    let addGym = try #require(coordinator.path.last?.addGym)
    addGym.name = "Box"
    await addGym.continueButtonTapped()

    #expect(coordinator.path.last?.step == OnboardingStep.equipment)
    #expect(logs.value.map(\.category) == [.onboarding])
  }

  @Test func finishingBaselineCompletesOnboarding() async throws {
    let finished = LockIsolated(false)
    let progress = OnboardingProgress(completedSteps: Set(OnboardingStep.allCases).subtracting([.baselineTests]))
    let coordinator = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in }
      $0.userClient.completeOnboardingStep = { _ in .notStarted }
      $0.userClient.completeOnboarding = { OnboardingProgress(completedAt: .mockNow) }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: .mock())
    }
    coordinator.onFinished = { finished.setValue(true) }

    let baseline = try #require(coordinator.path.last?.baselineTests)
    await baseline.testInFirstSessionButtonTapped()

    #expect(finished.value)
    #expect(coordinator.profile.baseline == .notTested)
  }

  @Test func setUpLaterFinishesOnboardingWithoutAGym() async throws {
    let finished = LockIsolated(false)
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations])
    // Nothing else is overridden: saving a gym or marking its step done fails the test.
    let coordinator = withDependencies {
      $0.userClient.completeOnboarding = { OnboardingProgress(completedAt: .mockNow) }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    }
    coordinator.onFinished = { finished.setValue(true) }

    let addGym = try #require(coordinator.path.last?.addGym)
    await addGym.setUpLaterButtonTapped()

    #expect(finished.value)
    #expect(coordinator.gym == nil)
  }

  @Test func finishFailureShowsAlertAndRetrySucceeds() async throws {
    let attempts = LockIsolated(0)
    let finished = LockIsolated(false)
    let progress = OnboardingProgress(completedSteps: Set(OnboardingStep.allCases).subtracting([.baselineTests]))
    let coordinator = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in }
      $0.userClient.completeOnboardingStep = { _ in .notStarted }
      $0.userClient.completeOnboarding = {
        attempts.withValue { $0 += 1 }
        if attempts.value == 1 { throw DiskFull() }
        return OnboardingProgress(completedAt: .mockNow)
      }
      $0.logger.log = { _ in }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: .mock())
    }
    coordinator.onFinished = { finished.setValue(true) }

    let baseline = try #require(coordinator.path.last?.baselineTests)
    await baseline.testInFirstSessionButtonTapped()
    expectNoDifference(coordinator.alert, AlertState<OnboardingCoordinator.FinishAlertAction>.completeOnboardingFailed)
    #expect(!finished.value)

    await coordinator.alertButtonTapped(.retry)
    #expect(finished.value)
    #expect(coordinator.alert == nil)
  }

  @Test func stepProgressFailureIsLoggedAndDoesNotBlock() async throws {
    let logs = LockIsolated<[LogEntry]>([])
    let progress = OnboardingProgress(completedSteps: [.goal])
    let coordinator = withDependencies {
      $0.userClient.saveTrainingProfile = { _ in }
      $0.userClient.completeOnboardingStep = { _ in throw DiskFull() }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      OnboardingCoordinator(user: .mock, progress: progress, profile: .mock, gym: nil)
    }

    let startingPoint = try #require(coordinator.path.last?.startingPoint)
    await startingPoint.continueButtonTapped()

    #expect(coordinator.path.last?.step == OnboardingStep.schedule)
    #expect(logs.value.count == 1)
  }
}
