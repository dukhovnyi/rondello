import DesignSystem
import SwiftUI

struct IconRowPage: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Group", note: "First and last rows round the group's corners.") {
        VStack(spacing: 0) {
          DSIconRow("Hotel gym, Lisbon", detail: "Hotel · 6 items", systemImage: "mappin.circle", isFirst: true, isLast: false) {}
          DSIconRow("Garage", detail: "Home · 9 items", systemImage: "mappin.circle", isFirst: false, isLast: false) {}
          DSIconRow("Home", detail: "Home · 4 items", systemImage: "mappin.circle", isFirst: false, isLast: true) {}
        }
      }
      PlaybookSection("Single") {
        DSIconRow("Home", detail: "Home · 4 items", systemImage: "mappin.circle", isFirst: true, isLast: true) {}
      }
    }
  }
}

#Preview {
  ScrollView { IconRowPage().padding() }.background(Color.ds.bg.canvas)
}
