import DesignSystem
import SwiftUI

struct GlyphLabelPage: View {
  var body: some View {
    PlaybookSection("In a row", note: "Glyphs here are stand-ins.") {
      DSFlowLayout {
        DSGlyphLabel("Rower", glyph: Image(systemName: "figure.rower"))
        DSGlyphLabel("BikeErg", glyph: Image(systemName: "bicycle"))
      }
    }
  }
}

#Preview {
  ScrollView { GlyphLabelPage().padding() }.background(Color.ds.bg.canvas)
}
