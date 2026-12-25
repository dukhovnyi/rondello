import SwiftUI

/// Figma `Glyph Row`: a glyph on a sunken tile, a title with a value, and a short text under it.
public struct DSGlyphRow: View {
  private let title: LocalizedStringKey
  private let value: LocalizedStringKey?
  private let message: LocalizedStringKey?
  private let glyph: Image?
  private let showsChevron: Bool

  /// - Parameters:
  ///   - glyph: A 48 pt template image; the row colors it. `nil` leaves the tile empty.
  ///   - showsChevron: For a row inside a button that opens details.
  public init(
    _ title: LocalizedStringKey,
    value: LocalizedStringKey? = nil,
    message: LocalizedStringKey? = nil,
    glyph: Image?,
    showsChevron: Bool = false
  ) {
    self.title = title
    self.value = value
    self.message = message
    self.glyph = glyph
    self.showsChevron = showsChevron
  }

  public var body: some View {
    HStack(alignment: .top, spacing: CGFloat.ds.spacing.l) {
      tile
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
        // Side by side when it fits, one under the other with large text.
        ViewThatFits(in: .horizontal) {
          HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.m) {
            titleText
            Spacer(minLength: 0)
            valueText
          }
          VStack(alignment: .leading, spacing: 2) {
            titleText
            valueText
          }
        }
        if let message {
          Text(message)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity, alignment: .leading)
      if showsChevron {
        Image(systemName: "chevron.right")
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(Color.ds.text.tertiary)
          .frame(height: 20)
          .accessibilityHidden(true)
      }
    }
    .contentShape(Rectangle())
    .accessibilityElement(children: .combine)
  }

  private var tile: some View {
    ZStack {
      RoundedRectangle(cornerRadius: CGFloat.ds.radius.glyphTile, style: .continuous).fill(Color.ds.bg.sunken)
      glyph?
        .renderingMode(.template)
        .resizable()
        .scaledToFit()
        .frame(width: 48, height: 48)
        .foregroundStyle(Color.ds.icon.default)
    }
    .frame(width: 72, height: 72)
    .accessibilityHidden(true)
  }

  private var titleText: some View {
    Text(title)
      .dsTextStyle(.bodyMSemibold)
      .foregroundStyle(Color.ds.text.primary)
  }

  @ViewBuilder private var valueText: some View {
    if let value {
      Text(value)
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.secondary)
    }
  }
}

#Preview("Glyph rows") {
  VStack(spacing: CGFloat.ds.spacing.l) {
    DSGlyphRow(
      "Rower", value: "12 cal", message: "Push with your legs, then pull to your ribs.",
      glyph: Image(systemName: "figure.rower")
    )
    DSGlyphRow("No glyph", value: "10 reps", glyph: nil)
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
