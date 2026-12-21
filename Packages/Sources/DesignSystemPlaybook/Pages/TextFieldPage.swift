import DesignSystem
import SwiftUI

struct TextFieldPage: View {
  @State private var text = ""
  @State private var label = "Gym name"
  @State private var placeholder = "Box Poblenou"
  @State private var helper = "Shown only to you"
  @State private var showsHelper = true
  @State private var hasError = false
  @State private var errorMessage = "Name is already used"
  @State private var isEnabled = true

  @State private var empty = ""
  @State private var filled = "Box Poblenou"
  @State private var long = "Box Poblenou — Carrer de Pere IV, 112, Barcelona"

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Tap the field to see the focused state.") {
        DSTextField(
          LocalizedStringKey(label),
          text: $text,
          placeholder: LocalizedStringKey(placeholder),
          helper: showsHelper ? LocalizedStringKey(helper) : nil,
          error: hasError ? LocalizedStringKey(errorMessage) : nil
        )
        .disabled(!isEnabled)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Label", text: $label)
        PlaybookTextInput(title: "Placeholder", text: $placeholder)
        Toggle(isOn: $showsHelper) { Text(verbatim: "Helper") }
        PlaybookTextInput(title: "Helper text", text: $helper)
        Toggle(isOn: $hasError) { Text(verbatim: "Error") }
        PlaybookTextInput(title: "Error text", text: $errorMessage)
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
      }
      PlaybookSection("States") {
        PlaybookState("Empty") {
          DSTextField("Gym name", text: $empty, placeholder: "Box Poblenou", helper: "Shown only to you")
        }
        PlaybookState("Filled") {
          DSTextField("Gym name", text: $filled, placeholder: "Box Poblenou", helper: "Shown only to you")
        }
        PlaybookState("Error") {
          DSTextField("Gym name", text: $filled, helper: "Shown only to you", error: "Name is already used")
        }
        PlaybookState("No helper") {
          DSTextField("Gym name", text: $filled)
        }
        PlaybookState("Disabled") {
          DSTextField("Gym name", text: $filled, helper: "Shown only to you").disabled(true)
        }
        PlaybookState("Long value") {
          DSTextField("Address", text: $long)
        }
      }
    }
  }
}

#Preview {
  ScrollView { TextFieldPage().padding() }.background(Color.ds.bg.canvas)
}
