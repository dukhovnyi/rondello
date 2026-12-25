import SwiftUI

/// Figma Gyms `Gym row`: icon tile, title, detail and a chevron. The row draws its own part of the
/// group's surface, so rows can live in a `List` (swipe actions) and still read as one card.
/// Stack rows without gaps.
public struct DSIconRow: View {
  private let title: LocalizedStringKey
  private let detail: LocalizedStringKey
  private let systemImage: String
  private let isFirst: Bool
  private let isLast: Bool
  private let action: () -> Void

  public init(
    _ title: LocalizedStringKey,
    detail: LocalizedStringKey,
    systemImage: String,
    isFirst: Bool,
    isLast: Bool,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.detail = detail
    self.systemImage = systemImage
    self.isFirst = isFirst
    self.isLast = isLast
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      HStack(spacing: CGFloat.ds.spacing.m) {
        Image(systemName: systemImage)
          .font(.system(size: 17, weight: .medium))
          .foregroundStyle(Color.ds.icon.default)
          .frame(width: 40, height: 40)
          .background(
            RoundedRectangle(cornerRadius: CGFloat.ds.radius.iconTile, style: .continuous).fill(Color.ds.bg.sunken)
          )
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .dsTextStyle(.bodyLSemibold)
            .foregroundStyle(Color.ds.text.primary)
          Text(detail)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        Image(systemName: "chevron.right")
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(Color.ds.icon.default)
          .frame(width: 18, height: 18)
          .accessibilityHidden(true)
      }
      .padding(.leading, CGFloat.ds.spacing.l)
      .padding(.trailing, 14)
      .padding(.vertical, 14)
      .background { surface }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
  }

  /// The border is a larger shape behind the fill, because rows in the middle have no top or bottom line.
  private var surface: some View {
    let line = CGFloat.ds.border.hairline
    return ZStack(alignment: .bottom) {
      shape(radius: CGFloat.ds.radius.panel).fill(Color.ds.card.border)
      shape(radius: CGFloat.ds.radius.panel - line)
        .fill(Color.ds.card.bg)
        .padding(.horizontal, line)
        .padding(.top, isFirst ? line : 0)
        .padding(.bottom, isLast ? line : 0)
      if !isLast {
        Rectangle()
          .fill(Color.ds.border.default)
          .frame(height: line)
          .padding(.leading, 68)
      }
    }
  }

  private func shape(radius: CGFloat) -> UnevenRoundedRectangle {
    UnevenRoundedRectangle(
      topLeadingRadius: isFirst ? radius : 0,
      bottomLeadingRadius: isLast ? radius : 0,
      bottomTrailingRadius: isLast ? radius : 0,
      topTrailingRadius: isFirst ? radius : 0,
      style: .continuous
    )
  }
}

#Preview("Icon rows") {
  VStack(spacing: 0) {
    DSIconRow("Hotel gym, Lisbon", detail: "Hotel · 6 items", systemImage: "mappin.circle", isFirst: true, isLast: false) {}
    DSIconRow("Home", detail: "Home · 4 items", systemImage: "mappin.circle", isFirst: false, isLast: true) {}
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
