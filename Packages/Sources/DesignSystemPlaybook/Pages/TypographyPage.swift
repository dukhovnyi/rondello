import DesignSystem
import SwiftUI

struct TypographyPage: View {
  @State private var sample = "Back squat 5×5"

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookControls {
        PlaybookTextInput(title: "Sample", text: $sample)
      }
      PlaybookSection("Text styles", note: "dsTextStyle(_:). Display = Fraunces (serif fallback until bundled), UI = SF Pro.") {
        ForEach(DSTextStyle.allCases, id: \.self) { style in
          PlaybookState("\(style)") {
            Text(verbatim: sample).dsTextStyle(style).foregroundStyle(Color.ds.text.primary)
          }
        }
      }
      PlaybookSection("Metrics", note: "Font.ds.metric(size:): SF Pro Expanded Heavy, tabular digits.") {
        ForEach([24, 44, 64], id: \.self) { size in
          PlaybookState("metric(size: \(size))") {
            Text(verbatim: "12:45 · 102.5").font(.ds.metric(size: CGFloat(size))).foregroundStyle(Color.ds.text.primary)
          }
        }
      }
      PlaybookSection("Text colors") {
        PlaybookState("text/primary") { Text(verbatim: sample).foregroundStyle(Color.ds.text.primary) }
        PlaybookState("text/secondary") { Text(verbatim: sample).foregroundStyle(Color.ds.text.secondary) }
        PlaybookState("text/tertiary") { Text(verbatim: sample).foregroundStyle(Color.ds.text.tertiary) }
        PlaybookState("text/brand") { Text(verbatim: sample).foregroundStyle(Color.ds.text.brand) }
        PlaybookState("text/inverse on bg/inverse") {
          Text(verbatim: sample)
            .foregroundStyle(Color.ds.text.inverse)
            .padding(CGFloat.ds.spacing.s)
            .background(Color.ds.bg.inverse)
        }
      }
      .dsTextStyle(.bodyL)
    }
  }
}

#Preview {
  ScrollView { TypographyPage().padding() }.background(Color.ds.bg.canvas)
}
