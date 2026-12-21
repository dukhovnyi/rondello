import DesignSystem
import SwiftUI

struct ChipPage: View {
  @State private var title = "4 days"
  @State private var isSelected = false
  @State private var isEnabled = true
  @State private var days = 4
  @State private var equipment: Set<String> = ["Barbell"]

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Tap the chip to toggle it.") {
        DSChip(LocalizedStringKey(title), isSelected: isSelected) { isSelected.toggle() }
          .disabled(!isEnabled)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Title", text: $title)
        Toggle(isOn: $isSelected) { Text(verbatim: "Selected") }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
      }
      PlaybookSection("States") {
        HStack(spacing: CGFloat.ds.spacing.s) {
          PlaybookState("Default") { DSChip("4 days", isSelected: false) {} }
          PlaybookState("Selected") { DSChip("4 days", isSelected: true) {} }
        }
        HStack(spacing: CGFloat.ds.spacing.s) {
          PlaybookState("Disabled") { DSChip("4 days", isSelected: false) {}.disabled(true) }
          PlaybookState("Disabled selected") { DSChip("4 days", isSelected: true) {}.disabled(true) }
        }
      }
      PlaybookSection("Single select") {
        HStack(spacing: CGFloat.ds.spacing.s) {
          ForEach(3...5, id: \.self) { value in
            DSChip("\(value) days", isSelected: days == value) { days = value }
          }
        }
      }
      PlaybookSection("Multi select") {
        HStack(spacing: CGFloat.ds.spacing.s) {
          ForEach(["Barbell", "Rower", "Bike"], id: \.self) { item in
            DSChip(LocalizedStringKey(item), isSelected: equipment.contains(item)) {
              if equipment.contains(item) { equipment.remove(item) } else { equipment.insert(item) }
            }
          }
        }
      }
      PlaybookSection("Long title") {
        DSChip("Assault bike and ski erg", isSelected: false) {}
      }
    }
  }
}

#Preview {
  ScrollView { ChipPage().padding() }.background(Color.ds.bg.canvas)
}
