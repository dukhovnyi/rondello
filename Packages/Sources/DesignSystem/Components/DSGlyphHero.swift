import SwiftUI

/// Figma exercise guide `Hero`: a large glyph on a sunken panel with the brand ring cut by its corner.
public struct DSGlyphHero: View {
  private let glyph: Image?
  private let caption: LocalizedStringKey?

  /// - Parameter glyph: A template image; the hero colors it.
  public init(glyph: Image?, caption: LocalizedStringKey? = nil) {
    self.glyph = glyph
    self.caption = caption
  }

  public var body: some View {
    Color.clear
      .frame(maxWidth: .infinity)
      .frame(height: 200)
      .overlay(alignment: .topLeading) {
        glyph?
          .renderingMode(.template)
          .resizable()
          .scaledToFit()
          .frame(width: 125, height: 125)
          .foregroundStyle(Color.ds.icon.default)
          .padding(.leading, 60)
          .padding(.top, 30)
          .accessibilityHidden(true)
      }
      .overlay(alignment: .bottomLeading) {
        if let caption {
          DSTag(caption, kind: .neutral)
            .padding(CGFloat.ds.spacing.l)
        }
      }
      .background(alignment: .topTrailing) {
        Circle()
          .strokeBorder(Color.ds.brand.primary, lineWidth: 34)
          .frame(width: 220, height: 220)
          .offset(x: 65, y: -40)
          .accessibilityHidden(true)
      }
      .background(Color.ds.bg.sunken)
      .clipShape(RoundedRectangle(cornerRadius: CGFloat.ds.radius.hero, style: .continuous))
  }
}

#Preview("Glyph hero") {
  DSGlyphHero(glyph: Image(systemName: "figure.rower"), caption: "Pattern: engine")
    .padding(CGFloat.ds.spacing.margin)
    .background(Color.ds.bg.canvas)
}
