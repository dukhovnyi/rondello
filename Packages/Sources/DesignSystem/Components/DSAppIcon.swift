import SwiftUI

/// Figma `Home screen icon`: the ring on a light or dark tile. Looks the same in both appearances of the app.
public struct DSAppIcon: View {
  private let scheme: ColorScheme
  private let size: CGFloat

  public init(_ scheme: ColorScheme, size: CGFloat = 56) {
    self.scheme = scheme
    self.size = size
  }

  public var body: some View {
    let shape = RoundedRectangle(cornerRadius: size * 0.229, style: .continuous)
    DSLogoMark(diameter: size * 0.6133)
      .frame(width: size, height: size)
      .background(shape.fill(Color.ds.bg.canvas))
      // The tile keeps its own colors whatever the app's appearance is.
      .environment(\.colorScheme, scheme)
      // Without an outline the tile that matches the surface behind it would disappear.
      .overlay { shape.strokeBorder(Color.ds.border.default, lineWidth: CGFloat.ds.border.hairline) }
      .accessibilityHidden(true)
  }
}

#Preview("App icons") {
  HStack(spacing: 24) {
    DSAppIcon(.light)
    DSAppIcon(.dark)
  }
  .padding()
  .background(Color.ds.bg.surface)
}
