import DesignSystem
import SwiftUI

struct LogoPage: View {
  @State private var variant: DSLogo.Variant = .lockupHorizontal
  @State private var height: CGFloat = 56

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        DSLogo(variant, height: height)
      }
      PlaybookControls {
        PlaybookPicker(title: "Variant", selection: $variant, options: DSLogo.Variant.allCases) { $0.rawValue }
        Stepper(value: $height, in: 16...160, step: 8) { Text(verbatim: "Height \(Int(height))") }
      }
      PlaybookSection("Variants") {
        PlaybookState("mark") { DSLogo(.mark, height: 56) }
        PlaybookState("wordmark") { DSLogo(.wordmark, height: 40) }
        PlaybookState("lockupHorizontal") { DSLogo(.lockupHorizontal, height: 48) }
        PlaybookState("lockupStacked") { DSLogo(.lockupStacked, height: 112) }
      }
      PlaybookSection("App icons", note: "DSAppIcon. The same in light and dark appearance.") {
        HStack(spacing: CGFloat.ds.spacing.xl) {
          DSAppIcon(.light, size: 72)
          DSAppIcon(.dark, size: 72)
        }
      }
      PlaybookSection("Small sizes") {
        HStack(spacing: CGFloat.ds.spacing.xl) {
          DSLogo(.mark, height: 16)
          DSLogo(.mark, height: 24)
          DSLogo(.lockupHorizontal, height: 24)
        }
      }
    }
  }
}

#Preview {
  ScrollView { LogoPage().padding() }.background(Color.ds.bg.canvas)
}
