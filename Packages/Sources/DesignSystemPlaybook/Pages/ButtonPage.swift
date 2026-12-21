import DesignSystem
import SwiftUI

struct ButtonPage: View {
  @State private var title = "Continue"
  @State private var variant: DSButtonStyle.Variant = .primary
  @State private var size: DSButtonStyle.Size = .large
  @State private var isEnabled = true
  @State private var showsIcon = true
  @State private var tapCount = 0

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground", note: "Press and hold to see the pressed state.") {
        DSButton(
          LocalizedStringKey(title),
          variant: variant,
          size: size,
          trailingSystemImage: showsIcon ? "arrow.right" : nil
        ) { tapCount += 1 }
        .disabled(!isEnabled)
        Text(verbatim: "Tapped \(tapCount)×").dsTextStyle(.bodyS).foregroundStyle(Color.ds.text.secondary)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Title", text: $title)
        PlaybookPicker(title: "Variant", selection: $variant, options: DSButtonStyle.Variant.allCases) { $0.rawValue }
        PlaybookPicker(title: "Size", selection: $size, options: DSButtonStyle.Size.allCases) { $0.rawValue }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
        Toggle(isOn: $showsIcon) { Text(verbatim: "Trailing arrow") }
      }
      ForEach(DSButtonStyle.Size.allCases, id: \.self) { size in
        PlaybookSection("Variants · \(size.rawValue)") {
          ForEach(DSButtonStyle.Variant.allCases, id: \.self) { variant in
            PlaybookState(variant.rawValue) {
              DSButton("Continue", variant: variant, size: size) {}
            }
          }
        }
      }
      PlaybookSection("Disabled") {
        ForEach(DSButtonStyle.Variant.allCases, id: \.self) { variant in
          PlaybookState(variant.rawValue) {
            DSButton("Continue", variant: variant) {}.disabled(true)
          }
        }
      }
      PlaybookSection("Edge cases") {
        PlaybookState("No icon") { DSButton("Continue", trailingSystemImage: nil) {} }
        PlaybookState("Long title") { DSButton("Start the first workout of the week", variant: .accent) {} }
        PlaybookState("Style on a custom label: .buttonStyle(.ds(.outline))") {
          Button {} label: { Label { Text(verbatim: "Add set") } icon: { Image(systemName: "plus") } }
            .buttonStyle(.ds(.outline))
        }
        PlaybookState(".buttonStyle(.ds(.ghost, size: .small))") {
          Button {} label: { Text(verbatim: "Skip") }.buttonStyle(.ds(.ghost, size: .small))
        }
      }
    }
  }
}

#Preview {
  ScrollView { ButtonPage().padding() }.background(Color.ds.bg.canvas)
}
