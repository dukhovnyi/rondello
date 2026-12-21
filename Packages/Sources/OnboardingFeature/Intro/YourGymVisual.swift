import DesignSystem
import SwiftUI

/// Illustration for the "Your gym. Your plan." page: a few checklist rows and the session they produce.
struct YourGymVisual: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      row("Rower", detail: "1 · Concept2", isOn: true)
      Divider()
      row("Sled", detail: "Push & pull · 1", isOn: true)
      Divider()
      row("SkiErg", detail: "Not in this gym", isOn: false)
      DSCard {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
          HStack {
            Text(verbatim: "B · Engine EMOM")
              .dsTextStyle(.bodyMSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Spacer()
            DSTag("Engine", kind: .category(.engine))
          }
          HStack {
            Text(verbatim: "Row 12 cal · Sled push 15 m")
            Spacer()
            Text(verbatim: "16 min")
          }
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
        }
      }
    }
  }

  private func row(_ title: String, detail: String, isOn: Bool) -> some View {
    Toggle(isOn: .constant(isOn)) {
      VStack(alignment: .leading, spacing: 2) {
        Text(verbatim: title)
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(isOn ? Color.ds.text.primary : Color.ds.text.tertiary)
        Text(verbatim: detail)
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
      }
    }
    .toggleStyle(.dsCheckbox)
    .allowsHitTesting(false)
  }
}
