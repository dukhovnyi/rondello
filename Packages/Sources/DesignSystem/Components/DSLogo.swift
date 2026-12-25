import SwiftUI

/// Figma `Logo`: red ring mark, "RONDELLO" wordmark, and lockups.
public struct DSLogo: View {
  public enum Variant: String, CaseIterable, Sendable {
    case mark
    case wordmark
    case lockupHorizontal
    case lockupStacked
  }

  private let variant: Variant
  private let height: CGFloat

  /// - Parameter height: Overall height of the logo.
  public init(_ variant: Variant = .lockupHorizontal, height: CGFloat = 56) {
    self.variant = variant
    self.height = height
  }

  public var body: some View {
    content
      .accessibilityElement()
      .accessibilityLabel(Text(verbatim: "Rondello"))
      .accessibilityAddTraits(.isImage)
  }

  @ViewBuilder
  private var content: some View {
    switch variant {
    case .mark:
      DSLogoMark(diameter: height)
    case .wordmark:
      wordmark(size: height)
    // Proportions from the Figma `Logo` lockups (ring, gap and wordmark size relative to height).
    case .lockupHorizontal:
      HStack(spacing: height * 0.245) {
        DSLogoMark(diameter: height * 0.84)
        wordmark(size: height * 0.98)
      }
    case .lockupStacked:
      VStack(spacing: height * 0.0876) {
        DSLogoMark(diameter: height * 0.5604)
        wordmark(size: height * 0.3503)
      }
    }
  }

  /// "RONDELLO" set solid (line height = font size, as in Figma).
  private func wordmark(size: CGFloat) -> some View {
    Text(verbatim: "RONDELLO")
      .font(.system(size: size, weight: .black))
      .tracking(-size * 0.02)
      .foregroundStyle(Color.ds.logo.wordmark)
      .lineLimit(1)
      .fixedSize()
      .frame(height: size)
  }
}

/// The ring: one round.
private struct DSLogoMark: View {
  let diameter: CGFloat

  var body: some View {
    Circle()
      .strokeBorder(Color.ds.logo.mark, lineWidth: diameter * 0.23)
      .frame(width: diameter, height: diameter)
  }
}

#Preview("Logo") {
  VStack(spacing: 24) {
    ForEach(DSLogo.Variant.allCases, id: \.self) { DSLogo($0) }
  }
  .padding()
  .background(Color.ds.bg.surface)
}
