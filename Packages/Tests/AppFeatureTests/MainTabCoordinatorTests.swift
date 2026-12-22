import AppFeature
import Testing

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

  @Test func tabBarHidesOnlyWhileTodayShowsAPushedScreen() {
    let coordinator = MainTabCoordinator()
    #expect(coordinator.isTabBarVisible)

    coordinator.today.profileButtonTapped()
    #expect(!coordinator.isTabBarVisible)

    coordinator.today.path.removeLast()
    #expect(coordinator.isTabBarVisible)
  }
}
