import DesignSystem
import SwiftUI

/// One named state of a component.
struct PlaybookState<Content: View>: View {
  private let name: String
  private let content: Content

  init(_ name: String, @ViewBuilder content: () -> Content) {
    self.name = name
    self.content = content()
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(verbatim: name)
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.tertiary)
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
