import DesignSystem
import SwiftUI

struct IconButtonPage: View {
  private static let symbols = ["plus", "xmark", "play.fill", "pause.fill", "chevron.right", "arrow.clockwise"]

  @State private var symbol = "plus"
  @State private var variant: DSIconButton.Variant = .accent
  @State private var isEnabled = true
  @State private var tapCount = 0

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        HStack(spacing: CGFloat.ds.spacing.l) {
          DSIconButton(systemImage: symbol, accessibilityLabel: "Sample", variant: variant) { tapCount += 1 }
            .disabled(!isEnabled)
          Text(verbatim: "Tapped \(tapCount)×").dsTextStyle(.bodyS).foregroundStyle(Color.ds.text.secondary)
        }
      }
      PlaybookControls {
        PlaybookPicker(title: "Symbol", selection: $symbol, options: Self.symbols) { $0 }
        PlaybookPicker(title: "Variant", selection: $variant, options: DSIconButton.Variant.allCases) { $0.rawValue }
        Toggle(isOn: $isEnabled) { Text(verbatim: "Enabled") }
      }
      PlaybookSection("Variants") {
        row(enabled: true)
      }
      PlaybookSection("Disabled") {
        row(enabled: false)
      }
    }
  }

  private func row(enabled: Bool) -> some View {
    HStack(alignment: .top, spacing: CGFloat.ds.spacing.l) {
      ForEach(DSIconButton.Variant.allCases, id: \.self) { variant in
        VStack(spacing: 6) {
          DSIconButton(systemImage: "plus", accessibilityLabel: "Add", variant: variant) {}
            .disabled(!enabled)
          Text(verbatim: variant.rawValue).dsTextStyle(.bodyS).foregroundStyle(Color.ds.text.tertiary)
        }
      }
    }
  }
}

#Preview {
  ScrollView { IconButtonPage().padding() }.background(Color.ds.bg.canvas)
}
