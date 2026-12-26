import DesignSystem
import SwiftUI

struct SessionRowPage: View {
  var body: some View {
    PlaybookSection("States", note: "The circle and the rest of the row are separate buttons.") {
      DSCard(padding: 0) {
        VStack(spacing: 0) {
          row("Done", .done)
          row("Current", .current)
          row("Next", .next)
          row("Skipped", .skipped)
          row("A long name that needs a second line in the row", .next)
        }
      }
    }
  }

  private func row(_ title: LocalizedStringKey, _ status: DSSessionRow.Status) -> some View {
    DSSessionRow(title, value: "8 min", status: status, hint: "Opens details", onToggle: {}, onTap: {})
  }
}

#Preview {
  ScrollView { SessionRowPage().padding() }.background(Color.ds.bg.canvas)
}
