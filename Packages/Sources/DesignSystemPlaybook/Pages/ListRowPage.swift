import DesignSystem
import SwiftUI

struct ListRowPage: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Tappable", note: "With an action the row shows a chevron.") {
        DSCard(padding: 0) {
          VStack(spacing: 0) {
            DSListRow("Goal", value: "Hybrid", showsDivider: false) {}
            DSListRow("Schedule", value: "4 × 60 min") {}
            DSListRow("Limitations", value: "Shoulder, elbow, wrist, lower back, hip, knee") {}
          }
        }
      }
      PlaybookSection("Destructive") {
        DSCard(padding: 0) {
          DSListRow(destructive: "Delete gym", showsDivider: false) {}
        }
      }
      PlaybookSection("Read-only") {
        DSCard(padding: 0) {
          DSListRow("Goal", value: "Hybrid", showsDivider: false)
        }
      }
    }
  }
}

#Preview {
  ScrollView { ListRowPage().padding() }.background(Color.ds.bg.canvas)
}
