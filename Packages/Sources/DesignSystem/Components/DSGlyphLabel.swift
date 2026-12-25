import SwiftUI

/// Figma exercise guide `Item`: a small glyph tile with its name beside it. Put labels in a `DSFlowLayout`.
public struct DSGlyphLabel: View {
  private let title: LocalizedStringKey
  private let glyph: Image

  /// - Parameter glyph: A template image; the label colors it.
  public init(_ title: LocalizedStringKey, glyph: Image) {
    self.title = title
    self.glyph = glyph
  }

  public var body: some View {
    HStack(spacing: CGFloat.ds.spacing.s) {
      glyph
        .renderingMode(.template)
        .resizable()
        .scaledToFit()
        .frame(width: 26, height: 26)
        .foregroundStyle(Color.ds.icon.default)
        .frame(width: 36, height: 36)
        .background(
          RoundedRectangle(cornerRadius: CGFloat.ds.radius.glyphTile, style: .continuous).fill(Color.ds.bg.sunken)
        )
        .accessibilityHidden(true)
      Text(title)
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.primary)
    }
  }
}

#Preview("Glyph labels") {
  HStack(spacing: CGFloat.ds.spacing.l) {
    DSGlyphLabel("Rower", glyph: Image(systemName: "figure.rower"))
    DSGlyphLabel("BikeErg", glyph: Image(systemName: "bicycle"))
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
