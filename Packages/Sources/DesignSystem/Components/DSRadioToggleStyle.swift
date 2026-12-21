import SwiftUI

/// Figma `Radio`: 22 pt circle, red with a check when selected. Label on the trailing side.
///
/// Radios are mutually exclusive, so bind each one to "is this option selected":
/// ```swift
/// Toggle("Beginner", isOn: Binding(get: { level == .beginner }, set: { if $0 { level = .beginner } }))
///   .toggleStyle(.dsRadio)
/// ```
public struct DSRadioToggleStyle: ToggleStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    Button {
      configuration.isOn = true
    } label: {
      HStack(spacing: CGFloat.ds.spacing.m) {
        dot(isOn: configuration.isOn)
        configuration.label
          .dsTextStyle(.bodyL)
          .foregroundStyle(Color.ds.text.primary)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .frame(minHeight: CGFloat.ds.size.hitTarget)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .dsDisabledAppearance()
    .accessibilityAddTraits(configuration.isOn ? [.isButton, .isSelected] : .isButton)
  }

  private func dot(isOn: Bool) -> some View {
    ZStack {
      if isOn {
        Circle().fill(Color.ds.control.on)
        Image(systemName: "checkmark")
          .font(.system(size: 10, weight: .bold))
          .foregroundStyle(Color.ds.control.check)
      } else {
        Circle().strokeBorder(Color.ds.control.border, lineWidth: CGFloat.ds.border.emphasis)
      }
    }
    .frame(width: 22, height: 22)
  }
}

public extension ToggleStyle where Self == DSRadioToggleStyle {
  static var dsRadio: DSRadioToggleStyle { DSRadioToggleStyle() }
}

#Preview("Radio") {
  @Previewable @State var selected = 0
  VStack {
    ForEach(0..<3) { index in
      Toggle("Option \(index + 1)", isOn: Binding(get: { selected == index }, set: { if $0 { selected = index } }))
        .toggleStyle(.dsRadio)
    }
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
