import DesignSystem
import SwiftUI

struct MainTabView: View {
  let coordinator: MainTabCoordinator

  var body: some View {
    VStack(spacing: 0) {
      // `TabView` keeps every tab's state alive; its own bar is replaced by `DSTabBar`.
      TabView(selection: Binding(get: { coordinator.selectedTab }, set: { coordinator.tabTapped($0) })) {
        ForEach(MainTab.allCases, id: \.self) { tab in
          TabPlaceholderView(title: tab.title)
            .toolbar(.hidden, for: .tabBar)
            .tag(tab)
        }
      }
      DSTabBar(
        items: MainTab.allCases.map { DSTabItem(id: $0, title: $0.title, systemImage: $0.systemImage) },
        selection: coordinator.selectedTab
      ) { coordinator.tabTapped($0) }
    }
    .background(Color.ds.bg.canvas)
  }
}

#Preview {
  MainTabView(coordinator: MainTabCoordinator())
}
