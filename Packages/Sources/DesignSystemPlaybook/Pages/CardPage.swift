import DesignSystem
import SwiftUI

struct CardPage: View {
  private enum CardStyle: String, CaseIterable { case surface, inverse }

  @State private var style: CardStyle = .surface
  @State private var isSelected = false
  @State private var padding: CGFloat = CGFloat.ds.spacing.l
  @State private var selectedWorkout = "Back squat 5×5"

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        DSCard(style: style == .surface ? .surface : .inverse, isSelected: isSelected, padding: padding) {
          sampleContent(inverse: style == .inverse, title: "Back squat 5×5")
        }
      }
      PlaybookControls {
        PlaybookPicker(title: "Style", selection: $style, options: CardStyle.allCases) { $0.rawValue }
        Toggle(isOn: $isSelected) { Text(verbatim: "Selected (surface only)") }
        Stepper(value: $padding, in: 0...32, step: 4) { Text(verbatim: "Padding \(Int(padding))") }
      }
      PlaybookSection("States") {
        PlaybookState("Surface") { DSCard { sampleContent(inverse: false, title: "Back squat 5×5") } }
        PlaybookState("Selected") { DSCard(isSelected: true) { sampleContent(inverse: false, title: "Back squat 5×5") } }
        PlaybookState("Inverse") { DSCard(style: .inverse) { sampleContent(inverse: true, title: "Back squat 5×5") } }
      }
      PlaybookSection("Selectable list", note: "Tap a card.") {
        ForEach(["Back squat 5×5", "AMRAP 12", "Row 5×500 m"], id: \.self) { workout in
          Button { selectedWorkout = workout } label: {
            DSCard(isSelected: selectedWorkout == workout) { sampleContent(inverse: false, title: workout) }
          }
          .buttonStyle(.plain)
          .accessibilityAddTraits(selectedWorkout == workout ? .isSelected : [])
        }
      }
    }
  }

  private func sampleContent(inverse: Bool, title: String) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      DSTag("Strength", kind: inverse ? .neutral : .category(.strength))
      Text(verbatim: title)
        .dsTextStyle(.bodyMSemibold)
        .foregroundStyle(inverse ? Color.ds.text.inverse : Color.ds.text.primary)
      Text(verbatim: "Work up to a heavy 5, then 4 sets at 85%.")
        .dsTextStyle(.bodyS)
        .foregroundStyle(inverse ? Color.ds.text.tertiary : Color.ds.text.secondary)
    }
  }
}

#Preview {
  ScrollView { CardPage().padding() }.background(Color.ds.bg.canvas)
}
