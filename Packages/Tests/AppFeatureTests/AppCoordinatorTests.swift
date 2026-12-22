import AppFeature
import AppUsageClient
import GymClient
import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import LoggerClient
import Models
import SwiftUI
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

    #expect(coordinator.flow.main?.selectedTab == .today)
    expectNoDifference(coordinator.user, .mock)
    #expect(recordedVersion.value == "1.0 (1)")
  }

  @Test func unfinishedOnboardingOpensOnboardingWithSavedAnswersAndHomeGym() async throws {
    let progress = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations, .gym])
    let gym = Gym.mock()
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { .mock(appVersion: $0) }
      $0.userClient.ensureUser = { .mock(homeGymID: gym.id) }
      $0.userClient.onboardingProgress = { progress }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.gymClient.fetchGym = { $0 == gym.id ? gym : nil }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()

    let onboarding = try #require(coordinator.flow.onboarding)
    #expect(onboarding.profile == .mock)
    #expect(onboarding.gym == gym)
    #expect(onboarding.path.last?.step == .equipment)
  }

  @Test func finishingOnboardingShowsMain() async throws {
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { .mock(appVersion: $0) }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { .notStarted }
      $0.userClient.fetchTrainingProfile = { .empty }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    try #require(coordinator.flow.onboarding).onFinished()

    #expect(coordinator.flow.main?.selectedTab == .today)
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
      $0.userClient.fetchTrainingProfile = { .empty }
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
    #expect(coordinator.flow.is(\.onboarding))
    #expect(logs.value.count == 1)
  }

  @Test func usageBookkeepingFailureIsLoggedAndDoesNotBlockLaunch() async {
    let logs = LockIsolated<[LogEntry]>([])
    let coordinator = withDependencies {
      $0.appUsageClient.recordLaunch = { _ in throw DiskFull() }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.onboardingProgress = { .notStarted }
      $0.userClient.fetchTrainingProfile = { .empty }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    #expect(coordinator.flow.is(\.onboarding))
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
      $0.userClient.fetchTrainingProfile = { .empty }
    } operation: {
      AppCoordinator(appVersion: "1.0 (1)")
    }

    await coordinator.task()
    await coordinator.task()
    #expect(launches.value == 1)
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

struct DiskFull: Error {}
