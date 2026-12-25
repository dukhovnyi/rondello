import SwiftUI

/// Figma `Equipment Tile`: grid item for the gym checklist. Selected = in this gym.
/// Put tiles in a grid with 10 pt gaps; a tile fills its column and is at least 108 pt tall.
public struct DSEquipmentTile: View {
  private let title: LocalizedStringKey
  private let glyph: Image
  private let isSelected: Bool
  private let action: () -> Void

  /// - Parameter glyph: A 48 pt template image; the tile colors it.
  public init(_ title: LocalizedStringKey, glyph: Image, isSelected: Bool, action: @escaping () -> Void) {
    self.title = title
    self.glyph = glyph
    self.isSelected = isSelected
    self.action = action
  }

  public var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.card, style: .continuous)
    Button(action: action) {
      VStack(spacing: CGFloat.ds.spacing.s) {
        glyph
          .renderingMode(.template)
          .resizable()
          .scaledToFit()
          .frame(width: 48, height: 48)
          .foregroundStyle(isSelected ? Color.ds.text.primary : Color.ds.text.tertiary)
          .accessibilityHidden(true)
        Text(title)
          .dsTextStyle(.bodyS)
          .fontWeight(.semibold)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
          .foregroundStyle(isSelected ? Color.ds.text.primary : Color.ds.text.secondary)
      }
      .padding(CGFloat.ds.spacing.s)
      .frame(maxWidth: .infinity, minHeight: 108)
      .background(shape.fill(Color.ds.card.bg))
      .overlay {
        shape.strokeBorder(
          isSelected ? Color.ds.card.borderSelected : Color.ds.card.border,
          lineWidth: isSelected ? CGFloat.ds.border.focus : CGFloat.ds.border.hairline
        )
      }
      .overlay(alignment: .topTrailing) {
        if isSelected {
          checkmark
        }
      }
      .contentShape(shape)
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  private var checkmark: some View {
    Image(systemName: "checkmark")
      .font(.system(size: 9, weight: .bold))
      .foregroundStyle(Color.ds.text.onPrimary)
      .frame(width: 20, height: 20)
      .background(Circle().fill(Color.ds.control.on))
      .padding(CGFloat.ds.spacing.s)
      .accessibilityHidden(true)
  }
}

#Preview("Equipment tiles") {
  HStack(spacing: 10) {
    DSEquipmentTile("Rower", glyph: Image(systemName: "figure.rower"), isSelected: true) {}
    DSEquipmentTile("BikeErg", glyph: Image(systemName: "bicycle"), isSelected: false) {}
    DSEquipmentTile("Running route", glyph: Image(systemName: "point.topleft.down.to.point.bottomright.curvepath"), isSelected: true) {}
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
