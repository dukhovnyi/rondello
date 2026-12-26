import AppFeature
import AppIconClient
import CasePaths
import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import LoggerClient
import Models
import OnboardingFeature
import PlanClient
import SettingsFeature
import TestSupport
import Testing
import UserClient

@MainActor
@Suite(.dependencies {
  $0.planClient.nextSession = { _, _ in .mock }
  $0.appIconClient.current = { .light }
})
struct TodayCoordinatorTests {
  @Test func profileButtonPushesProfileWithTheSameDependencies() async throws {
    let coordinator = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
    } operation: {
      TodayCoordinator()
    }

    coordinator.root.profileButtonTapped()

    let profile = try #require(coordinator.path.last?.profile?.root)
    await profile.task()
    #expect(profile.state == .loaded(.mock, .mock))
  }

  @Test func doneSessionOpensOnce() {
    let coordinator = TodayCoordinator()
    let workout = Workout.mock(endedAt: .mockNow)
    coordinator.root.doneSessionTapped(workout)
    coordinator.root.doneSessionTapped(workout)
    #expect(coordinator.path == [.workout(workout)])
  }

  @Test func doubleTapPushesProfileOnce() {
    let coordinator = TodayCoordinator()
    coordinator.root.profileButtonTapped()
    coordinator.root.profileButtonTapped()
    #expect(coordinator.path.count == 1)
  }

  @Test(arguments: ProfileModel.Field.allCases)
  func rowOpensItsEditorOnce(field: ProfileModel.Field) async throws {
    let (coordinator, profile) = try await openProfile()

    profile.rowTapped(field)
    profile.rowTapped(field)

    #expect(coordinator.path.count == 2)
    let editor = try #require(coordinator.path.last?.profile)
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
    let goal = try #require(coordinator.path.last?.profile?.goal)
    #expect(goal.selected == .hybrid)

    goal.goalTapped(.fitnessRacing)
    await goal.continueButtonTapped()

    var expected = TrainingProfile.mock
    expected.goal = .fitnessRacing
    #expect(saved.value == expected)
    #expect(coordinator.path == [.profile(.root(profile))])
    #expect(profile.state == .loaded(.mock, expected))
  }

  @Test func secondEditKeepsTheFirst() async throws {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let (coordinator, profile) = try await openProfile { saved.setValue($0) }
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.profile?.goal)
    goal.goalTapped(.fitnessRacing)
    await goal.continueButtonTapped()

    profile.rowTapped(.returnMode)
    let startingPoint = try #require(coordinator.path.last?.profile?.startingPoint)
    startingPoint.returningToggled(false)
    await startingPoint.continueButtonTapped()

    #expect(saved.value?.goal == .fitnessRacing)
    #expect(saved.value?.isReturnMode == false)
  }

  @Test func failedSaveStaysOnTheEditor() async throws {
    let (coordinator, profile) = try await openProfile { _ in throw DiskFull() }
    profile.rowTapped(.schedule)
    let schedule = try #require(coordinator.path.last?.profile?.schedule)

    await schedule.continueButtonTapped()

    #expect(schedule.alert != nil)
    #expect(coordinator.path.last?.profile?.schedule === schedule)
    #expect(profile.state == .loaded(.mock, .mock))
  }

  /// Going back while the save is still running must not pop another screen.
  @Test func saveFinishingAfterBackLeavesProfileOpen() async throws {
    let (coordinator, profile) = try await openProfile()
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.profile?.goal)
    coordinator.path.removeLast()

    await goal.continueButtonTapped()

    #expect(coordinator.path == [.profile(.root(profile))])
  }

  @Test func choosingAGymUpdatesTodayAndClosesTheSheet() async throws {
    let hotel = Gym.mock(id: UUID(2), name: "Hotel")
    let coordinator = withDependencies {
      $0.gymClient.fetchGyms = { [.mock(), hotel] }
      $0.gymClient.chooseGym = { _ in }
    } operation: {
      TodayCoordinator()
    }
    await coordinator.root.gymChosen(.mock())
    coordinator.root.gymButtonTapped()
    let sheet = try #require(coordinator.chooseGym)
    await sheet.task()

    sheet.gymTapped(hotel.id)
    await sheet.trainHereButtonTapped()

    #expect(coordinator.root.gym == hotel)
    #expect(coordinator.chooseGym == nil)
  }

  @Test func cancelClosesTheSheetWithoutChangingTheGym() async throws {
    let coordinator = TodayCoordinator()
    await coordinator.root.gymChosen(.mock())
    coordinator.root.gymButtonTapped()
    let sheet = try #require(coordinator.chooseGym)
    #expect(sheet.selectedID == Gym.mock().id)

    sheet.cancelButtonTapped()

    #expect(coordinator.chooseGym == nil)
    #expect(coordinator.root.gym == .mock())
  }

  @Test func addingTheFirstGymOpensItsChecklistThenReturnsToToday() async throws {
    let home = LockIsolated<Gym.ID?>(nil)
    let coordinator = withDependencies {
      $0.uuid = .incrementing
      $0.date.now = .mockNow
      $0.gymClient.saveGym = { $0 }
      $0.userClient.fetchUser = { .mock }
      $0.userClient.updateUser = { user in
        home.setValue(user.homeGymID)
        return user
      }
    } operation: {
      TodayCoordinator()
    }
    coordinator.root.addGymButtonTapped()
    coordinator.root.gymButtonTapped()
    #expect(coordinator.path.count == 1)
    let addGym = try #require(coordinator.path.last?.addGym)
    #expect(addGym.onSetUpLater == nil)

    await addGym.continueButtonTapped()
    let equipment = try #require(coordinator.path.last?.equipment)
    #expect(home.value == equipment.gym.id)
    // Leaving the checklist now would still keep the gym.
    #expect(coordinator.root.gym == equipment.gym)

    await equipment.saveButtonTapped()
    #expect(coordinator.path.isEmpty)
    #expect(coordinator.root.gym?.id == equipment.gym.id)
  }

  @Test func savingBaselineTestsReturnsToTodayWithThem() async throws {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let coordinator = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      TodayCoordinator()
    }
    coordinator.root.baselineTestsButtonTapped()
    coordinator.root.baselineTestsButtonTapped()
    #expect(coordinator.path.count == 1)
    let baseline = try #require(coordinator.path.last?.baselineTests)
    baseline.pushUpsText = "20"

    await baseline.buildButtonTapped()

    #expect(saved.value?.baseline.pushUps == 20)
    #expect(coordinator.root.trainingProfile.baseline.pushUps == 20)
    #expect(coordinator.path.isEmpty)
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
    coordinator.root.profileButtonTapped()
    let profile = try #require(coordinator.path.last?.profile?.root)
    await profile.task()
    return (coordinator, profile)
  }
}
