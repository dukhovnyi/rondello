import DesignSystem
import SwiftUI

struct TabBarPage: View {
  @State private var selection = 0

  private let items = [
    DSTabItem(id: 0, title: "Today", systemImage: "bolt"),
    DSTabItem(id: 1, title: "Plan", systemImage: "calendar"),
    DSTabItem(id: 2, title: "Progress", systemImage: "chart.line.uptrend.xyaxis"),
    DSTabItem(id: 3, title: "Gyms", systemImage: "mappin.circle"),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Tap a tab to select it.") {
        DSTabBar(items: items, selection: selection) { selection = $0 }
      }
      PlaybookSection("States") {
        ForEach(items) { item in
          DSTabBar(items: items, selection: item.id) { _ in }
        }
        DSTabBar(
          items: [
            DSTabItem(id: 0, title: "Today", systemImage: "bolt", status: "Workout in progress"),
            DSTabItem(id: 1, title: "Plan", systemImage: "calendar"),
          ],
          selection: 1
        ) { _ in }
      }
    }
  }
}

#Preview {
  ScrollView { TabBarPage().padding() }.background(Color.ds.bg.canvas)
}
