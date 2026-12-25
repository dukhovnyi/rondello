import DesignSystem
import SwiftUI

struct GlyphRowPage: View {
  var body: some View {
    PlaybookSection("States", note: "Glyphs here are stand-ins.") {
      VStack(spacing: CGFloat.ds.spacing.l) {
        DSGlyphRow(
          "Row",
          value: "12 cal",
          message: "Push with your legs, lean back a little, then pull to your ribs.",
          glyph: Image(systemName: "figure.rower")
        )
        DSGlyphRow("Title and value only", value: "10 reps", glyph: Image(systemName: "bicycle"))
        DSGlyphRow("Opens details", value: "10 reps", glyph: Image(systemName: "bicycle"), showsChevron: true)
        DSGlyphRow("No glyph", message: "The tile stays, so rows line up.", glyph: nil)
      }
    }
  }
}

#Preview {
  ScrollView { GlyphRowPage().padding() }.background(Color.ds.bg.canvas)
}
