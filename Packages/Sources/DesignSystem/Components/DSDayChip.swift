import SwiftUI

/// 44 pt round toggle for a weekday (Figma schedule step, "Preferred days").
/// Selected: inverse fill; default: surface fill with a hairline border.
public struct DSDayChip: View {
  private let title: LocalizedStringKey
  private let isSelected: Bool
  private let action: () -> Void

  public init(_ title: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) {
    self.title = title
    self.isSelected = isSelected
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Text(title)
        .dsTextStyle(.bodyMSemibold)
        .foregroundStyle(isSelected ? Color.ds.text.inverse : Color.ds.text.primary)
        .frame(width: CGFloat.ds.size.hitTarget, height: CGFloat.ds.size.hitTarget)
        .background(Circle().fill(isSelected ? Color.ds.bg.inverse : Color.ds.bg.surface))
        .overlay {
          if !isSelected {
            Circle().strokeBorder(Color.ds.border.default, lineWidth: CGFloat.ds.border.hairline)
          }
        }
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }
}

#Preview("Day chip") {
  HStack {
    DSDayChip("M", isSelected: true) {}
    DSDayChip("T", isSelected: false) {}
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
