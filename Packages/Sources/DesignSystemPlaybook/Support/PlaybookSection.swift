import DesignSystem
import SwiftUI

/// A titled block of component states. In compare mode it renders the content once per appearance.
struct PlaybookSection<Content: View>: View {
  private let title: String
  private let note: String?
  private let content: () -> Content

  @Environment(\.playbookComparesAppearances) private var comparesAppearances

  init(_ title: String, note: String? = nil, @ViewBuilder content: @escaping () -> Content) {
    self.title = title
    self.note = note
    self.content = content
  }

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      Text(verbatim: title)
        .dsTextStyle(.labelCapsL)
        .foregroundStyle(Color.ds.text.primary)
      if let note {
        Text(verbatim: note)
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
      }
      if comparesAppearances {
        PlaybookPanel(caption: "Light") { content() }
          .environment(\.colorScheme, .light)
        PlaybookPanel(caption: "Dark") { content() }
          .environment(\.colorScheme, .dark)
      } else {
        PlaybookPanel(caption: nil) { content() }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
