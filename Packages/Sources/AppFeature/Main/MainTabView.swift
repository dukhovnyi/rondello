import DesignSystem
import SwiftUI

struct MainTabView: View {
  let coordinator: MainTabCoordinator

  var body: some View {
    VStack(spacing: 0) {
      // `TabView` keeps every tab's state alive; its own bar is replaced by `DSTabBar`.
      TabView(selection: Binding(get: { coordinator.selectedTab }, set: { coordinator.tabTapped($0) })) {
        ForEach(MainTab.allCases, id: \.self) { tab in
          root(of: tab)
            .toolbar(.hidden, for: .tabBar)
            .tag(tab)
        }
      }
      if coordinator.isTabBarVisible {
        DSTabBar(
          items: MainTab.allCases.map {
            DSTabItem(
              id: $0, title: $0.title, systemImage: $0.systemImage,
              status: coordinator.showsLiveDot(on: $0) ? "Workout in progress" : nil
            )
          },
          selection: coordinator.selectedTab
        ) { coordinator.tabTapped($0) }
      }
    }
    .background(Color.ds.bg.canvas)
  }

  @ViewBuilder private func root(of tab: MainTab) -> some View {
    switch tab {
    case .today: TodayCoordinatorView(coordinator: coordinator.today)
    case .gyms: GymsCoordinatorView(coordinator: coordinator.gyms)
    case .plan: PlanCoordinatorView(coordinator: coordinator.plan)
    case .progress: TabPlaceholderView(title: tab.title)
    }
  }
}

#Preview {
  MainTabView(coordinator: MainTabCoordinator())
}
