import DesignSystem
import SwiftUI

struct GlyphItemPage: View {
  var body: some View {
    PlaybookSection("Grid", note: "Read-only. To pick items, use Equipment Tile.") {
      HStack(alignment: .top, spacing: CGFloat.ds.spacing.s) {
        DSGlyphItem("Rower", glyph: Image(systemName: "figure.rower"))
        DSGlyphItem("BikeErg", glyph: Image(systemName: "bicycle"))
        DSGlyphItem("Resistance bands", glyph: Image(systemName: "oval"))
      }
    }
  }
}

#Preview {
  ScrollView { GlyphItemPage().padding() }.background(Color.ds.bg.canvas)
}
