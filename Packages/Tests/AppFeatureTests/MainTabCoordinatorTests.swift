import AppFeature
import Dependencies
import Foundation
import GymClient
import Models
import PlanClient
import TestSupport
import Testing
import UserClient

@MainActor
struct MainTabCoordinatorTests {
  @Test func startsOnToday() {
    #expect(MainTabCoordinator().selectedTab == .today)
  }

  @Test func tabsAreInDesignOrder() {
    #expect(MainTab.allCases == [.today, .plan, .progress, .gyms])
  }

  @Test(arguments: MainTab.allCases)
  func tappingTabSelectsIt(tab: MainTab) {
    let coordinator = MainTabCoordinator()
    coordinator.tabTapped(tab)
    #expect(coordinator.selectedTab == tab)
  }

  @Test func tabBarHidesWhileGymsShowsAPushedScreen() {
    let coordinator = withDependencies { $0.uuid = .incrementing } operation: { MainTabCoordinator(selectedTab: .gyms) }
    #expect(coordinator.isTabBarVisible)
    coordinator.gyms.root.addGymButtonTapped()
    #expect(!coordinator.isTabBarVisible)
    coordinator.tabTapped(.today)
    #expect(coordinator.isTabBarVisible)
  }

  @Test(arguments: [nil, Date.mockNow]) func dotMarksTodayWhileAWorkoutRuns(endedAt: Date?) async {
    let coordinator = withDependencies {
      $0.date.now = .mockNow
      $0.calendar = Calendar(identifier: .gregorian)
      $0.gymClient.lastChosenGymID = { Gym.mock().id }
      $0.gymClient.fetchGym = { _ in .mock() }
      $0.userClient.fetchUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.planClient.nextSession = { _, _ in .mock }
      $0.planClient.earlierSession = { _ in nil }
      $0.planClient.latestWorkout = { .mock(startedAt: .mockNow, endedAt: endedAt) }
    } operation: {
      MainTabCoordinator()
    }
    await coordinator.today.root.refresh()
    #expect(!coordinator.showsLiveDot(on: .today))
    coordinator.tabTapped(.plan)
    #expect(coordinator.showsLiveDot(on: .today) == (endedAt == nil))
    #expect(!coordinator.showsLiveDot(on: .plan))
  }

  @Test func tabBarHidesOnlyWhileTodayShowsAPushedScreen() {
    let coordinator = MainTabCoordinator()
    #expect(coordinator.isTabBarVisible)

    coordinator.today.root.profileButtonTapped()
    #expect(!coordinator.isTabBarVisible)

    coordinator.today.path.removeLast()
    #expect(coordinator.isTabBarVisible)
  }
}
