import DesignSystem
import SwiftUI

struct PlaybookPageRow: View {
  let page: PlaybookPage

  var body: some View {
    HStack(spacing: CGFloat.ds.spacing.m) {
      Image(systemName: page.systemImage)
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(Color.ds.brand.primary)
        .frame(width: 28)
      VStack(alignment: .leading, spacing: 2) {
        Text(verbatim: page.title).dsTextStyle(.bodyMSemibold).foregroundStyle(Color.ds.text.primary)
        Text(verbatim: page.symbol).dsTextStyle(.bodyS).foregroundStyle(Color.ds.text.secondary)
      }
      Spacer(minLength: 0)
      Image(systemName: "chevron.right")
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(Color.ds.icon.muted)
    }
    .contentShape(Rectangle())
  }
}
