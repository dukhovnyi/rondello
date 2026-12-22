import DesignSystem
import SwiftUI

/// Illustration for the "Your gym. Your plan." page: a few checklist rows and the session they produce.
struct YourGymVisual: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      VStack(spacing: 0) {
        DSEquipmentRow("Rower", detail: "1 · Concept2", isOn: true, showsDisclosure: true)
        DSEquipmentRow("Sled", detail: "Push & pull · 1", isOn: true, showsDisclosure: true)
        DSEquipmentRow("SkiErg", detail: "Not in this gym", isOn: false, showsDisclosure: true)
      }
      Image(systemName: "chevron.down")
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(Color.ds.text.primary)
        .frame(width: 24, height: 24)
      DSCard(padding: 14) {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
          HStack(spacing: CGFloat.ds.spacing.s) {
            Text(verbatim: "B · Engine EMOM")
              .dsTextStyle(.bodyLSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Spacer(minLength: 0)
            DSTag("Engine", kind: .category(.engine))
          }
          HStack(alignment: .top, spacing: CGFloat.ds.spacing.s) {
            Text(verbatim: "Row 12 cal · Sled push 15 m")
            Spacer(minLength: 0)
            Text(verbatim: "16 min")
          }
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
        }
        .frame(minHeight: 100 - 2 * 14, alignment: .top)
      }
    }
  }
}
