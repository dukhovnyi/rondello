import DesignSystem
import SwiftUI

struct CheckboxPage: View {
  @State private var label = "Barbell"
  @State private var isOn = true
  @State private var isEnabled = true
  @State private var equipment: Set<String> = ["Barbell", "Rower"]

  private let allEquipment = ["Barbell", "Rower", "Ski erg", "Pull-up bar"]

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        Toggle(LocalizedStringKey(label), isOn: $isOn)
          .toggleStyle(.dsCheckbox)
          .disabled(!isEnabled)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Label", text: $label)
        Toggle(isOn: $isOn) { Text(verbatim: "Checked") }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
      }
      PlaybookSection("States") {
        PlaybookState("Checked") { Toggle("Barbell", isOn: .constant(true)).toggleStyle(.dsCheckbox) }
        PlaybookState("Unchecked") { Toggle("Barbell", isOn: .constant(false)).toggleStyle(.dsCheckbox) }
        PlaybookState("Disabled checked") { Toggle("Barbell", isOn: .constant(true)).toggleStyle(.dsCheckbox).disabled(true) }
        PlaybookState("Disabled unchecked") { Toggle("Barbell", isOn: .constant(false)).toggleStyle(.dsCheckbox).disabled(true) }
        PlaybookState("Long label") {
          Toggle("Competition kettlebells, 8 to 32 kg in 4 kg steps", isOn: .constant(true)).toggleStyle(.dsCheckbox)
        }
      }
      PlaybookSection("Checklist") {
        ForEach(allEquipment, id: \.self) { item in
          Toggle(LocalizedStringKey(item), isOn: Binding(
            get: { equipment.contains(item) },
            set: { if $0 { equipment.insert(item) } else { equipment.remove(item) } }
          ))
          .toggleStyle(.dsCheckbox)
        }
      }
    }
  }
}

#Preview {
  ScrollView { CheckboxPage().padding() }.background(Color.ds.bg.canvas)
}
