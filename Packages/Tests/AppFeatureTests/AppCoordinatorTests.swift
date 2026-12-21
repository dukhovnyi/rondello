import AppFeature
import AppUsageClient
import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import LoggerClient
import Models
import SwiftUI
import SwiftUINavigation
import TestSupport
import Testing
import UserClient

@MainActor
struct AppCoordinatorTests {
  @Test func returningUserWithFinishedOnboardingGoesToMain() async {
    let recordedVersion = LockIsolated<String?>(nil)
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { version in
        recordedVersion.setValue(version)
        return .mock(appVersion: version)
      }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { OnboardingProgress(completedAt: .mockNow) }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()

    #expect(coordinator.flow == .main)
    expectNoDifference(coordinator.user, .mock)
    #expect(recordedVersion.value == "1.0 (1)")
  }

  @Test func unfinishedOnboardingResumes() async {
    let progress = OnboardingProgress(completedSteps: [.goal])
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { .mock(appVersion: $0) }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { progress }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()

    #expect(coordinator.flow == .onboarding(progress))
    #expect(coordinator.flow.onboarding?.nextStep == .startingPoint)
  }

  @Test func storageFailureIsLoggedShowsLaunchFailedAndRetryRecovers() async {
    let shouldFail = LockIsolated(true)
    let logs = LockIsolated<[LogEntry]>([])
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { .mock(appVersion: $0) }
      $0.userClient.ensureUser = {
        if shouldFail.value { throw DiskFull() }
        return .mock
      }
      $0.userClient.onboardingProgress = { .notStarted }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    #expect(coordinator.flow == .launchFailed)
    #expect(logs.value.map(\.category) == [.appLaunch])
    #expect(logs.value.map(\.level) == [.error])

    shouldFail.setValue(false)
    await coordinator.retryButtonTapped()
    #expect(coordinator.flow == .onboarding(.notStarted))
    #expect(logs.value.count == 1)
  }

  @Test func usageBookkeepingFailureIsLoggedAndDoesNotBlockLaunch() async {
    let logs = LockIsolated<[LogEntry]>([])
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { _ in throw DiskFull() }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { .notStarted }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    #expect(coordinator.flow == .onboarding(.notStarted))
    #expect(logs.value.map(\.category) == [.persistence])
  }

  @Test func launchIsRecordedOncePerProcess() async {
    let launches = LockIsolated(0)
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = {
        launches.withValue { $0 += 1 }
        return .mock(appVersion: $0)
      }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { .notStarted }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    await coordinator.task()
    #expect(launches.value == 1)
  }

  @Test func getStartedCompletesOnboardingAndShowsMain() async {
    let completed = LockIsolated(false)
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { .mock(appVersion: $0) }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { .notStarted }
      $0.userClient.completeOnboarding = {
        completed.setValue(true)
        return OnboardingProgress(completedAt: .mockNow)
      }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    await coordinator.getStartedButtonTapped()

    #expect(completed.value)
    #expect(coordinator.flow == .main)
  }

  @Test func failedGetStartedShowsAlertAndStaysInOnboarding() async {
    let coordinator = withDependencies {
      $0.userClient.completeOnboarding = { throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.getStartedButtonTapped()

    #expect(coordinator.flow == .launching)
    expectNoDifference(coordinator.destination?.alert, .completeOnboardingFailed)
  }

  @Test func alertRetryCompletesOnboarding() async {
    let attempts = LockIsolated(0)
    let coordinator = withDependencies {
      $0.userClient.completeOnboarding = {
        attempts.withValue { $0 += 1 }
        if attempts.value == 1 { throw DiskFull() }
        return OnboardingProgress(completedAt: .mockNow)
      }
      $0.logger.log = { _ in }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.getStartedButtonTapped()
    await coordinator.alertButtonTapped(.retryGetStarted)

    #expect(attempts.value == 2)
    #expect(coordinator.destination == nil)
    #expect(coordinator.flow == .main)
  }

  @Test func alertCancelDismissesWithoutRetrying() async {
    let attempts = LockIsolated(0)
    let coordinator = withDependencies {
      $0.userClient.completeOnboarding = {
        attempts.withValue { $0 += 1 }
        throw DiskFull()
      }
      $0.logger.log = { _ in }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.getStartedButtonTapped()
    await coordinator.alertButtonTapped(nil)

    #expect(attempts.value == 1)
    #expect(coordinator.destination == nil)
  }

  @Test func activityFailureIsLogged() async {
    let logs = LockIsolated<[LogEntry]>([])
    let coordinator = withDependencies {
      $0.appUsageClient.recordActivity = { throw DiskFull() }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.scenePhaseChanged(to: .background)
    #expect(logs.value.map(\.category) == [.persistence])
  }

  @Test(arguments: [ScenePhase.active, .background])
  func activeOrBackgroundRecordsActivity(phase: ScenePhase) async {
    let recorded = LockIsolated(0)
    let coordinator = withDependencies {
      $0.appUsageClient.recordActivity = { recorded.withValue { $0 += 1 } }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.scenePhaseChanged(to: phase)
    #expect(recorded.value == 1)
  }

  @Test func inactiveRecordsNothing() async {
    let coordinator = AppCoordinator(appVersion: "1.0 (1)")
    await coordinator.scenePhaseChanged(to: .inactive)
  }
}

private struct DiskFull: Error {}
