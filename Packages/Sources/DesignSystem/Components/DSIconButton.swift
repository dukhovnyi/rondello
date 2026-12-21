import SwiftUI

/// Figma `Icon Button`: 44 pt round button with an SF Symbol.
public struct DSIconButton: View {
  public enum Variant: String, CaseIterable, Sendable {
    case accent, primary, surface, outline
  }

  private let systemImage: String
  private let accessibilityLabel: LocalizedStringKey
  private let variant: Variant
  private let action: () -> Void

  /// - Parameter accessibilityLabel: Required: the button has no visible text.
  public init(
    systemImage: String,
    accessibilityLabel: LocalizedStringKey,
    variant: Variant = .accent,
    action: @escaping () -> Void
  ) {
    self.systemImage = systemImage
    self.accessibilityLabel = accessibilityLabel
    self.variant = variant
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .font(.system(size: 17, weight: .semibold))
    }
    .buttonStyle(DSIconButtonStyle(variant: variant))
    .accessibilityLabel(Text(accessibilityLabel))
  }
}

private struct DSIconButtonStyle: ButtonStyle {
  let variant: DSIconButton.Variant
  @Environment(\.isEnabled) private var isEnabled

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .foregroundStyle(isEnabled ? foreground : Color.ds.button.disabled.fg)
      .frame(width: CGFloat.ds.size.iconButton, height: CGFloat.ds.size.iconButton)
      .background {
        if let background { Circle().fill(isEnabled ? background : Color.ds.button.disabled.bg) }
      }
      .overlay {
        if let border { Circle().strokeBorder(border, lineWidth: borderWidth) }
      }
      .contentShape(Circle())
      .opacity(configuration.isPressed ? 0.75 : 1)
  }

  private var foreground: DSColorToken {
    switch variant {
    case .accent: Color.ds.button.accent.fg
    case .primary: Color.ds.button.primary.fg
    case .surface: Color.ds.icon.default
    case .outline: Color.ds.button.outline.fg
    }
  }

  private var background: DSColorToken? {
    switch variant {
    case .accent: Color.ds.button.accent.bg
    case .primary: Color.ds.button.primary.bg
    case .surface: Color.ds.card.bg
    case .outline: nil
    }
  }

  private var border: DSColorToken? {
    switch variant {
    case .surface: Color.ds.card.border
    case .outline: Color.ds.button.outline.border
    case .accent, .primary: nil
    }
  }

  private var borderWidth: CGFloat {
    variant == .outline ? CGFloat.ds.border.emphasis : CGFloat.ds.border.hairline
  }
}

#Preview("Icon buttons") {
  HStack(spacing: 20) {
    ForEach(DSIconButton.Variant.allCases, id: \.self) { variant in
      DSIconButton(systemImage: "plus", accessibilityLabel: "Add", variant: variant) {}
    }
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
