import DesignSystem
import PlanFeature
import SwiftUI

/// The system tab bar: Liquid Glass on iOS 26 and later, the classic one before.
struct MainTabView: View {
  let coordinator: MainTabCoordinator

  var body: some View {
    TabView(selection: Binding(get: { coordinator.selectedTab }, set: { coordinator.tabTapped($0) })) {
      ForEach(MainTab.allCases, id: \.self) { tab in
        root(of: tab)
          .toolbar(coordinator.isTabBarVisible ? .visible : .hidden, for: .tabBar)
          .tabItem { Label(tab.title, systemImage: tab.systemImage) }
          .badge(badge(for: tab))
          .tag(tab)
      }
    }
    .tint(Color.ds.tabbar.active)
    .modifier(WorkoutAccessoryModifier(workout: coordinator.workoutInBackground) { coordinator.workoutAccessoryTapped() })
  }

  /// Where the strip above the bar is not available, a mark on Today says that a workout is going on.
  private func badge(for tab: MainTab) -> Text? {
    if #available(iOS 26.1, *) { return nil }
    guard tab == .today, coordinator.workoutInBackground != nil else { return nil }
    return Text(verbatim: " ").accessibilityLabel(Text("Workout in progress"))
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
