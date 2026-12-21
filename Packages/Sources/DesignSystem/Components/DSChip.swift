import SwiftUI

/// Figma `Chip`: single- or multi-select pill.
public struct DSChip: View {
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
        .lineLimit(1)
        .foregroundStyle(isSelected ? Color.ds.chip.selected.fg : Color.ds.chip.default.fg)
        .padding(.vertical, 9)
        .padding(.horizontal, CGFloat.ds.spacing.l)
        .background(Capsule(style: .circular).fill(isSelected ? Color.ds.chip.selected.bg : Color.ds.chip.default.bg))
        .overlay {
          if !isSelected {
            Capsule(style: .circular).strokeBorder(Color.ds.chip.default.border, lineWidth: CGFloat.ds.border.hairline)
          }
        }
        .frame(minHeight: CGFloat.ds.size.hitTarget)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .dsDisabledAppearance()
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }
}

#Preview("Chips") {
  HStack {
    DSChip("3 days", isSelected: false) {}
    DSChip("4 days", isSelected: true) {}
    DSChip("5 days", isSelected: false) {}
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
