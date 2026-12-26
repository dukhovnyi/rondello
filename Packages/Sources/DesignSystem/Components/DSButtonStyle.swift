import SwiftUI

/// Figma `Button`: Primary (black), Accent (red), Yellow, Outline, Ghost, Destructive; sizes L 56 pt and S 40 pt.
///
/// Use `DSButton` for the standard label with a trailing arrow, or apply the style to any button:
/// `Button("Skip") { … }.buttonStyle(.ds(.ghost, size: .small))`.
public struct DSButtonStyle: ButtonStyle {
  public enum Variant: String, CaseIterable, Sendable {
    /// Main CTA: full-width black block.
    case primary
    /// Red accent.
    case accent
    /// Promo / secondary.
    case yellow
    case outline
    case ghost
    case destructive
  }

  public enum Size: String, CaseIterable, Sendable {
    /// 56 pt, fills the available width.
    case large
    /// 40 pt, hugs its content.
    case small
  }

  public let variant: Variant
  public let size: Size

  public init(_ variant: Variant = .primary, size: Size = .large) {
    self.variant = variant
    self.size = size
  }

  public func makeBody(configuration: Configuration) -> some View {
    DSButtonStyleBody(configuration: configuration, variant: variant, size: size)
  }
}

public extension ButtonStyle where Self == DSButtonStyle {
  /// Rondello button style.
  static func ds(_ variant: DSButtonStyle.Variant = .primary, size: DSButtonStyle.Size = .large) -> DSButtonStyle {
    DSButtonStyle(variant, size: size)
  }
}

private struct DSButtonStyleBody: View {
  let configuration: ButtonStyleConfiguration
  let variant: DSButtonStyle.Variant
  let size: DSButtonStyle.Size

  @Environment(\.isEnabled) private var isEnabled

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous)
    configuration.label
      .dsTextStyle(size == .large ? .labelCapsL : .labelCaps)
      .lineLimit(1)
      .padding(.horizontal, size == .large ? 20 : 14)
      .frame(
        maxWidth: size == .large ? .infinity : nil,
        minHeight: size == .large ? CGFloat.ds.size.buttonLarge : CGFloat.ds.size.buttonSmall
      )
      .foregroundStyle(foreground)
      .background { if let background { shape.fill(background) } }
      .overlay { if let border { shape.strokeBorder(border, lineWidth: CGFloat.ds.border.emphasis) } }
      .contentShape(shape)
      .opacity(dimsWhenPressed && configuration.isPressed ? 0.75 : 1)
      .frame(minHeight: CGFloat.ds.size.hitTarget)
  }

  private var isPressed: Bool { configuration.isPressed }

  private var foreground: DSColorToken {
    guard isEnabled else { return Color.ds.button.disabled.fg }
    return switch variant {
    case .primary: Color.ds.button.primary.fg
    case .accent: Color.ds.button.accent.fg
    case .yellow: Color.ds.button.yellow.fg
    case .outline: Color.ds.button.outline.fg
    case .ghost: Color.ds.button.ghost.fg
    case .destructive: Color.ds.button.destructive.fg
    }
  }

  private var background: DSColorToken? {
    switch variant {
    case .primary: isEnabled ? Color.ds.button.primary.bg : Color.ds.button.disabled.bg
    case .accent:
      !isEnabled ? Color.ds.button.disabled.bg : isPressed ? Color.ds.brand.primaryPressed : Color.ds.button.accent.bg
    case .yellow:
      !isEnabled ? Color.ds.button.disabled.bg : isPressed ? Color.ds.brand.secondaryPressed : Color.ds.button.yellow.bg
    case .outline, .ghost, .destructive: nil
    }
  }

  private var border: DSColorToken? {
    guard variant == .outline else { return nil }
    return isEnabled ? Color.ds.button.outline.border : Color.ds.button.disabled.fg
  }

  /// Accent and yellow have dedicated pressed colors; the others dim.
  private var dimsWhenPressed: Bool {
    variant != .accent && variant != .yellow
  }
}
