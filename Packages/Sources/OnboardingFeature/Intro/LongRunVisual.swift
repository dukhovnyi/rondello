import DesignSystem
import SwiftUI

/// Illustration for the "Train for the long run." page: categories and a logged return-mode set list.
struct LongRunVisual: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      HStack(spacing: CGFloat.ds.spacing.xl) {
        DSCategoryGlyph(.strength, size: 32)
        DSCategoryGlyph(.metcon, size: 32)
        DSCategoryGlyph(.engine, size: 32)
      }
      .padding(.bottom, CGFloat.ds.spacing.s)
      Text(verbatim: "Careful start · Week 1")
        .dsLabelStyle()
        .foregroundStyle(Color.ds.text.secondary)
      setRow(1, load: "50", isDone: true)
      setRow(2, load: "52.5", isDone: true)
      setRow(3, load: "55", isDone: false)
      Label {
        Text(verbatim: "Every set saved on this device")
      } icon: {
        Image(systemName: "checkmark.circle")
          .foregroundStyle(Color.ds.state.success)
      }
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
    }
  }

  private func setRow(_ number: Int, load: String, isDone: Bool) -> some View {
    HStack(spacing: CGFloat.ds.spacing.l) {
      Text(verbatim: "\(number)").dsTextStyle(.bodyMSemibold)
      Text(verbatim: "5 reps").dsTextStyle(.bodyM).foregroundStyle(Color.ds.text.secondary)
      Spacer()
      Text(verbatim: load).dsTextStyle(.bodyMSemibold)
      Text(verbatim: "5").dsTextStyle(.bodyMSemibold)
      Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
        .foregroundStyle(isDone ? Color.ds.state.success : Color.ds.brand.primary)
    }
    .foregroundStyle(Color.ds.text.primary)
    .padding(CGFloat.ds.spacing.m)
    .background(isDone ? Color.ds.bg.surface : Color.ds.tint.primary)
  }
}
