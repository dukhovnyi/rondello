import DesignSystem
import SwiftUI

struct ChecklistRowPage: View {
  var body: some View {
    PlaybookSection("States", note: "Done, current and upcoming, stacked in a card without padding.") {
      DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
        VStack(spacing: 0) {
          DSChecklistRow(
            1, title: "Goal & schedule", detail: "Hybrid · 4 days a week", status: .done, showsDivider: false
          )
          DSChecklistRow(2, title: "Add your gym", detail: "Tick the equipment you have", status: .current)
          DSChecklistRow(
            3, title: "Baseline tests", detail: "Optional · then your first week is ready", status: .upcoming
          )
        }
      }
    }
  }
}

#Preview {
  ScrollView { ChecklistRowPage().padding() }.background(Color.ds.bg.canvas)
}
