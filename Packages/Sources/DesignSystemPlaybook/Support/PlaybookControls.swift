import DesignSystem
import SwiftUI

/// Native controls that drive a page's playground. Rendered once, even in compare mode.
struct PlaybookControls<Content: View>: View {
  @ViewBuilder let content: () -> Content

  var body: some View {
    DSCard {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        Text(verbatim: "Controls").dsLabelStyle().foregroundStyle(Color.ds.text.secondary)
        content()
      }
      .dsTextStyle(.bodyM)
      .foregroundStyle(Color.ds.text.primary)
    }
  }
}
