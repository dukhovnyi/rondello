import DesignSystem
import SwiftUI

struct RadioPage: View {
  private let levels = ["Beginner", "Intermediate", "Advanced"]

  @State private var selected = "Beginner"
  @State private var isEnabled = true

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Single choice: selecting one deselects the others.") {
        ForEach(levels, id: \.self) { level in
          Toggle(LocalizedStringKey(level), isOn: Binding(
            get: { selected == level },
            set: { if $0 { selected = level } }
          ))
          .toggleStyle(.dsRadio)
        }
        .disabled(!isEnabled)
      }
      PlaybookControls {
        PlaybookPicker(title: "Selected", selection: $selected, options: levels) { $0 }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
      }
      PlaybookSection("States") {
        PlaybookState("Selected") { Toggle("Beginner", isOn: .constant(true)).toggleStyle(.dsRadio) }
        PlaybookState("Not selected") { Toggle("Beginner", isOn: .constant(false)).toggleStyle(.dsRadio) }
        PlaybookState("Disabled selected") { Toggle("Beginner", isOn: .constant(true)).toggleStyle(.dsRadio).disabled(true) }
        PlaybookState("Disabled not selected") { Toggle("Beginner", isOn: .constant(false)).toggleStyle(.dsRadio).disabled(true) }
        PlaybookState("Long label") {
          Toggle("Returning after a long break (more than a year)", isOn: .constant(false)).toggleStyle(.dsRadio)
        }
      }
    }
  }
}

#Preview {
  ScrollView { RadioPage().padding() }.background(Color.ds.bg.canvas)
}
