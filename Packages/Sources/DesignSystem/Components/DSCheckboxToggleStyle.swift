import SwiftUI

/// Figma `Checkbox`: 24 pt square, black when checked. Label on the trailing side.
///
/// `Toggle("Barbell", isOn: $hasBarbell).toggleStyle(.dsCheckbox)`
public struct DSCheckboxToggleStyle: ToggleStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    Button {
      configuration.isOn.toggle()
    } label: {
      HStack(spacing: CGFloat.ds.spacing.m) {
        box(isOn: configuration.isOn)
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
    .accessibilityRepresentation {
      Toggle(isOn: configuration.$isOn) { configuration.label }
    }
  }

  private func box(isOn: Bool) -> some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.control, style: .continuous)
    return ZStack {
      if isOn {
        shape.fill(Color.ds.checkbox.on)
        Image(systemName: "checkmark")
          .font(.system(size: 12, weight: .bold))
          .foregroundStyle(Color.ds.checkbox.check)
      } else {
        shape.fill(Color.ds.card.bg)
        shape.strokeBorder(Color.ds.control.border, lineWidth: CGFloat.ds.border.emphasis)
      }
    }
    .frame(width: 24, height: 24)
  }
}

public extension ToggleStyle where Self == DSCheckboxToggleStyle {
  static var dsCheckbox: DSCheckboxToggleStyle { DSCheckboxToggleStyle() }
}

#Preview("Checkbox") {
  @Previewable @State var on = true
  @Previewable @State var off = false
  VStack {
    Toggle("Barbell", isOn: $on).toggleStyle(.dsCheckbox)
    Toggle("Rower", isOn: $off).toggleStyle(.dsCheckbox)
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
