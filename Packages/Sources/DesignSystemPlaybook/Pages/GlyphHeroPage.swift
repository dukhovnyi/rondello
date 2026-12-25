import DesignSystem
import SwiftUI

struct GlyphHeroPage: View {
  var body: some View {
    PlaybookSection("States", note: "Glyphs here are stand-ins.") {
      VStack(spacing: CGFloat.ds.spacing.l) {
        DSGlyphHero(glyph: Image(systemName: "figure.rower"), caption: "Pattern: engine")
        DSGlyphHero(glyph: Image(systemName: "bicycle"))
      }
    }
  }
}

#Preview {
  ScrollView { GlyphHeroPage().padding() }.background(Color.ds.bg.canvas)
}
