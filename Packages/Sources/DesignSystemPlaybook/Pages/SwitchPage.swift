import DesignSystem
import SwiftUI

struct SwitchPage: View {
  @State private var label = "Reminders"
  @State private var isOn = true
  @State private var isEnabled = true
  @State private var hidesLabel = false

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Animation respects Reduce Motion.") {
        Group {
          if hidesLabel {
            Toggle(LocalizedStringKey(label), isOn: $isOn).labelsHidden()
          } else {
            Toggle(LocalizedStringKey(label), isOn: $isOn)
          }
        }
        .toggleStyle(.dsSwitch)
        .disabled(!isEnabled)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Label", text: $label)
        Toggle(isOn: $isOn) { Text(verbatim: "On") }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
        Toggle(isOn: $hidesLabel) { Text(verbatim: "Labels hidden") }
      }
      PlaybookSection("States") {
        PlaybookState("On") { Toggle("Reminders", isOn: .constant(true)).toggleStyle(.dsSwitch) }
        PlaybookState("Off") { Toggle("Reminders", isOn: .constant(false)).toggleStyle(.dsSwitch) }
        PlaybookState("Disabled on") { Toggle("Reminders", isOn: .constant(true)).toggleStyle(.dsSwitch).disabled(true) }
        PlaybookState("Disabled off") { Toggle("Reminders", isOn: .constant(false)).toggleStyle(.dsSwitch).disabled(true) }
        PlaybookState("Long label") {
          Toggle("Lower loads by 30% after a break of more than two weeks", isOn: .constant(true)).toggleStyle(.dsSwitch)
        }
      }
    }
  }
}

#Preview {
  ScrollView { SwitchPage().padding() }.background(Color.ds.bg.canvas)
}
