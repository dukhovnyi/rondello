import AppFeature
import CasePaths
import Dependencies
import DependenciesTestSupport
import LoggerClient
import Models
import OnboardingFeature
import SettingsFeature
import TestSupport
import Testing
import UserClient

@MainActor
struct TodayCoordinatorTests {
  @Test func profileButtonPushesProfileWithTheSameDependencies() async throws {
    let coordinator = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
    } operation: {
      TodayCoordinator()
    }

    coordinator.profileButtonTapped()

    let profile = try #require(coordinator.path.last?.profile)
    await profile.task()
    #expect(profile.state == .loaded(.mock, .mock))
  }

  @Test func doubleTapPushesProfileOnce() {
    let coordinator = TodayCoordinator()
    coordinator.profileButtonTapped()
    coordinator.profileButtonTapped()
    #expect(coordinator.path.count == 1)
  }

  @Test(arguments: ProfileModel.Field.allCases)
  func rowOpensItsEditorOnce(field: ProfileModel.Field) async throws {
    let (coordinator, profile) = try await openProfile()

    profile.rowTapped(field)
    profile.rowTapped(field)

    #expect(coordinator.path.count == 2)
    let editor = try #require(coordinator.path.last)
    switch field {
    case .goal: #expect(editor.is(\.goal))
    case .schedule: #expect(editor.is(\.schedule))
    case .returnMode: #expect(editor.is(\.startingPoint))
    case .limitations: #expect(editor.is(\.limitations))
    }
  }

  @Test func savingAnAnswerStoresItReturnsToProfileAndShowsIt() async throws {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let (coordinator, profile) = try await openProfile { saved.setValue($0) }
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.goal)
    #expect(goal.selected == .hybrid)

    goal.goalTapped(.fitnessRacing)
    await goal.continueButtonTapped()

    var expected = TrainingProfile.mock
    expected.goal = .fitnessRacing
    #expect(saved.value == expected)
    #expect(coordinator.path == [.profile(profile)])
    #expect(profile.state == .loaded(.mock, expected))
  }

  @Test func secondEditKeepsTheFirst() async throws {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let (coordinator, profile) = try await openProfile { saved.setValue($0) }
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.goal)
    goal.goalTapped(.fitnessRacing)
    await goal.continueButtonTapped()

    profile.rowTapped(.returnMode)
    let startingPoint = try #require(coordinator.path.last?.startingPoint)
    startingPoint.returningToggled(false)
    await startingPoint.continueButtonTapped()

    #expect(saved.value?.goal == .fitnessRacing)
    #expect(saved.value?.isReturnMode == false)
  }

  @Test func failedSaveStaysOnTheEditor() async throws {
    let (coordinator, profile) = try await openProfile { _ in throw DiskFull() }
    profile.rowTapped(.schedule)
    let schedule = try #require(coordinator.path.last?.schedule)

    await schedule.continueButtonTapped()

    #expect(schedule.alert != nil)
    #expect(coordinator.path.last?.schedule === schedule)
    #expect(profile.state == .loaded(.mock, .mock))
  }

  /// Going back while the save is still running must not pop another screen.
  @Test func saveFinishingAfterBackLeavesProfileOpen() async throws {
    let (coordinator, profile) = try await openProfile()
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.goal)
    coordinator.path.removeLast()

    await goal.continueButtonTapped()

    #expect(coordinator.path == [.profile(profile)])
  }

  private func openProfile(
    save: @escaping @Sendable (TrainingProfile) async throws -> Void = { _ in }
  ) async throws -> (TodayCoordinator, ProfileModel) {
    let coordinator = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.userClient.saveTrainingProfile = save
      $0.logger.log = { _ in }
    } operation: {
      TodayCoordinator()
    }
    coordinator.profileButtonTapped()
    let profile = try #require(coordinator.path.last?.profile)
    await profile.task()
    return (coordinator, profile)
  }
}
