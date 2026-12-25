import AppFeature
import AppIconClient
import Dependencies
import DependenciesTestSupport
import Models
import SettingsFeature
import TestSupport
import Testing

@MainActor
@Suite(.dependencies {
  $0.appIconClient.current = { .light }
  $0.userClient.ensureUser = { .mock }
  $0.userClient.fetchTrainingProfile = { .mock }
  $0.userClient.saveTrainingProfile = { _ in }
})
struct PlanCoordinatorTests {
  @Test func profileButtonOpensProfileOnceAndItsEditors() async throws {
    let coordinator = PlanCoordinator()
    coordinator.root.profileButtonTapped()
    coordinator.root.profileButtonTapped()
    #expect(coordinator.path.count == 1)

    let profile = try #require(coordinator.path.last?.profile?.root)
    await profile.task()
    profile.rowTapped(.goal)
    let goal = try #require(coordinator.path.last?.profile?.goal)
    await goal.continueButtonTapped()
    #expect(coordinator.path == [.profile(.root(profile))])
  }

  @Test func choosingDaysReturnsToThePlan() async throws {
    let coordinator = PlanCoordinator()
    coordinator.root.chooseDaysButtonTapped()
    let schedule = try #require(coordinator.path.last?.profile?.schedule)
    await schedule.continueButtonTapped()
    #expect(coordinator.path.isEmpty)
  }

  @Test func aWorkoutOpensOnce() {
    let coordinator = PlanCoordinator()
    let workout = Workout.mock(startedAt: .mockNow)
    coordinator.root.onWorkout(workout, false)
    coordinator.root.onWorkout(workout, false)
    #expect(coordinator.path == [.workout(workout, isActive: false)])
  }

  @Test func tabBarHidesWhileProfileIsOpen() {
    let main = MainTabCoordinator(selectedTab: .plan)
    #expect(main.isTabBarVisible)
    main.plan.root.profileButtonTapped()
    #expect(!main.isTabBarVisible)
    main.tabTapped(.today)
    #expect(main.isTabBarVisible)
  }
}
