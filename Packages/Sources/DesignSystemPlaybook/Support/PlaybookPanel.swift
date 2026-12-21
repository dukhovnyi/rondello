import DesignSystem
import SwiftUI

/// Canvas-colored frame around component states, so they render on the background they're designed for.
struct PlaybookPanel<Content: View>: View {
  let caption: String?
  @ViewBuilder let content: () -> Content

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.card, style: .continuous)
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      if let caption {
        Text(verbatim: caption).dsLabelStyle().foregroundStyle(Color.ds.text.tertiary)
      }
      content()
    }
    .padding(CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(shape.fill(Color.ds.bg.canvas))
    .overlay(shape.strokeBorder(Color.ds.border.default, lineWidth: CGFloat.ds.border.hairline))
  }
}
