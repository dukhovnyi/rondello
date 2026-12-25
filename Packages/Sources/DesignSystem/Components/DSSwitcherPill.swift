import SwiftUI

/// Figma `Gym switcher`: a pill that shows the current choice and opens a picker.
public struct DSSwitcherPill: View {
  private let label: LocalizedStringKey?
  private let value: LocalizedStringKey
  private let systemImage: String
  private let showsChevron: Bool
  private let action: () -> Void

  /// - Parameters:
  ///   - label: Quiet text before the value ("Training at").
  ///   - value: The current choice. Pass user text as `"\(name)"`.
  ///   - showsChevron: Off when there is nothing to pick from yet ("Add a gym").
  public init(
    _ label: LocalizedStringKey? = nil,
    value: LocalizedStringKey,
    systemImage: String,
    showsChevron: Bool = true,
    action: @escaping () -> Void
  ) {
    self.label = label
    self.value = value
    self.systemImage = systemImage
    self.showsChevron = showsChevron
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        Image(systemName: systemImage)
          .font(.system(size: 14, weight: .medium))
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityHidden(true)
        if let label {
          Text(label)
            .dsTextStyle(.bodyM)
            .foregroundStyle(Color.ds.text.secondary)
            .fixedSize()
        }
        Text(value)
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(Color.ds.text.primary)
        if showsChevron {
          Image(systemName: "chevron.down")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Color.ds.text.secondary)
            .accessibilityHidden(true)
        }
      }
      .lineLimit(1)
      .padding(.leading, CGFloat.ds.spacing.m)
      .padding(.trailing, 10)
      .padding(.vertical, 7)
      .background(Capsule(style: .circular).fill(Color.ds.bg.surface))
      .overlay {
        Capsule(style: .circular).strokeBorder(Color.ds.border.default, lineWidth: CGFloat.ds.border.hairline)
      }
      // The pill is 36 pt tall; the tappable area is not.
      .frame(minHeight: CGFloat.ds.size.hitTarget)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

#Preview("Switcher pill") {
  VStack(alignment: .leading) {
    DSSwitcherPill("Training at", value: "Box Poblenou", systemImage: "mappin.circle") {}
    DSSwitcherPill(value: "Add a gym", systemImage: "mappin.circle", showsChevron: false) {}
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
