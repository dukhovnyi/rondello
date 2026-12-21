import DesignSystem
import SwiftUI

/// Scrollable screen for one page.
struct PlaybookPageView: View {
  let page: PlaybookPage

  var body: some View {
    ScrollView {
      PlaybookPageContent(page: page)
        .padding(CGFloat.ds.spacing.margin)
    }
    .background(Color.ds.bg.canvas)
    .navigationTitle(Text(verbatim: page.title))
    .navigationBarTitleDisplayMode(.inline)
  }
}
