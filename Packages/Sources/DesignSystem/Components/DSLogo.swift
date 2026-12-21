import SwiftUI

/// Figma `Logo`: red ring mark, "RONDA" wordmark, and lockups.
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
      .accessibilityLabel(Text(verbatim: "RONDA"))
      .accessibilityAddTraits(.isImage)
  }

  @ViewBuilder
  private var content: some View {
    switch variant {
    case .mark:
      DSLogoMark(diameter: height)
    case .wordmark:
      wordmark(height: height)
    case .lockupHorizontal:
      HStack(spacing: height * 0.25) {
        DSLogoMark(diameter: height * 0.8)
        wordmark(height: height)
      }
    case .lockupStacked:
      VStack(spacing: height * 0.06) {
        DSLogoMark(diameter: height * 0.56)
        wordmark(height: height * 0.36)
      }
    }
  }

  private func wordmark(height: CGFloat) -> some View {
    Text(verbatim: "RONDA")
      .font(.system(size: height * 0.86, weight: .black))
      .tracking(-height * 0.02)
      .foregroundStyle(Color.ds.logo.wordmark)
      .lineLimit(1)
      .fixedSize()
      .frame(height: height)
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
