import SwiftUI

/// Figma gym sheet `Item`: read-only glyph on a sunken tile with a caption. Put items in a three-column grid.
public struct DSGlyphItem: View {
  private let title: LocalizedStringKey
  private let glyph: Image

  /// - Parameter glyph: A template image; the item colors it.
  public init(_ title: LocalizedStringKey, glyph: Image) {
    self.title = title
    self.glyph = glyph
  }

  public var body: some View {
    VStack(spacing: 6) {
      glyph
        .renderingMode(.template)
        .resizable()
        .scaledToFit()
        .frame(width: 32, height: 32)
        .foregroundStyle(Color.ds.icon.default)
        .frame(width: 48, height: 48)
        .background(
          RoundedRectangle(cornerRadius: CGFloat.ds.radius.glyphTile, style: .continuous).fill(Color.ds.bg.sunken)
        )
        .accessibilityHidden(true)
      Text(title)
        .dsTextStyle(.bodyS)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.ds.text.primary)
    }
    .frame(maxWidth: .infinity)
  }
}

#Preview("Glyph items") {
  HStack(alignment: .top) {
    DSGlyphItem("Rower", glyph: Image(systemName: "figure.rower"))
    DSGlyphItem("BikeErg", glyph: Image(systemName: "bicycle"))
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
