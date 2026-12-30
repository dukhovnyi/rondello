import DesignSystem
import SwiftUI

/// Illustration for the "Train for the long run." page: categories and the blocks of a return-mode workout.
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
      blockRow("Warm-up", minutes: 9, isDone: true)
      blockRow("Squat strength", minutes: 18, isDone: true)
      blockRow("Engine intervals", minutes: 14, isDone: false)
      Label {
        Text(verbatim: "Every block saved on this device")
      } icon: {
        Image(systemName: "checkmark.circle")
          .foregroundStyle(Color.ds.state.success)
      }
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
    }
  }

  private func blockRow(_ name: String, minutes: Int, isDone: Bool) -> some View {
    HStack(spacing: CGFloat.ds.spacing.l) {
      Text(verbatim: name).dsTextStyle(.bodyMSemibold)
      Spacer()
      Text(verbatim: "\(minutes) min").dsTextStyle(.bodyM).foregroundStyle(Color.ds.text.secondary)
      Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
        .foregroundStyle(isDone ? Color.ds.state.success : Color.ds.brand.primary)
    }
    .foregroundStyle(Color.ds.text.primary)
    .padding(CGFloat.ds.spacing.m)
    .background(isDone ? Color.ds.bg.surface : Color.ds.tint.primary)
  }
}
