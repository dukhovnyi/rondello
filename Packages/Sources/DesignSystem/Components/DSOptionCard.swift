import DesignSystem
import SwiftUI

/// Figma `Option Card`: swatch, title, detail and a trailing radio. The whole card is the button.
public struct DSOptionCard<Swatch: View>: View {
  private let title: LocalizedStringKey
  private let detail: LocalizedStringKey
  private let isSelected: Bool
  private let swatchSize: CGFloat
  private let swatch: Swatch
  private let action: () -> Void

  public init(
    _ title: LocalizedStringKey,
    detail: LocalizedStringKey,
    isSelected: Bool,
    swatchSize: CGFloat = 42,
    @ViewBuilder swatch: () -> Swatch,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.detail = detail
    self.isSelected = isSelected
    self.swatchSize = swatchSize
    self.swatch = swatch()
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      DSCard(isSelected: isSelected) {
        HStack(spacing: CGFloat.ds.spacing.l) {
          swatch
            .frame(width: swatchSize, height: swatchSize)
            .accessibilityHidden(true)
          VStack(alignment: .leading, spacing: 2) {
            Text(title)
              .dsTextStyle(.bodyMSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Text(detail)
              .dsTextStyle(.bodyS)
              .foregroundStyle(Color.ds.text.secondary)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          DSRadioIndicator(isOn: isSelected)
        }
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
  }
}

/// Visual twin of `DSRadioToggleStyle`'s dot, for cards whose whole surface is the control.
struct DSRadioIndicator: View {
  let isOn: Bool

  var body: some View {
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
    .accessibilityHidden(true)
  }
}

#Preview("Option card") {
  VStack(spacing: 12) {
    DSOptionCard("Functional fitness", detail: "WODs, gymnastics and barbell work", isSelected: false) {
      RoundedRectangle(cornerRadius: 4).fill(Color.ds.category.metcon)
    } action: {}
    DSOptionCard("Hybrid", detail: "A balanced mix of both. Recommended", isSelected: true) {
      RoundedRectangle(cornerRadius: 4).fill(Color.ds.category.engine)
    } action: {}
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
