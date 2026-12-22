import SwiftUI

/// Figma `Equipment Row`: checkbox, name, detail line and an optional disclosure chevron,
/// with a hairline above. Unchecked rows dim the name.
public struct DSEquipmentRow: View {
  private let title: LocalizedStringKey
  private let detail: LocalizedStringKey?
  private let isOn: Bool
  private let showsDisclosure: Bool
  private let action: (() -> Void)?

  /// - Parameters:
  ///   - action: Toggles the row. `nil` makes it a static illustration.
  ///   - showsDisclosure: Trailing chevron, for rows that open a detail editor.
  public init(
    _ title: LocalizedStringKey,
    detail: LocalizedStringKey? = nil,
    isOn: Bool,
    showsDisclosure: Bool = false,
    action: (() -> Void)? = nil
  ) {
    self.title = title
    self.detail = detail
    self.isOn = isOn
    self.showsDisclosure = showsDisclosure
    self.action = action
  }

  public var body: some View {
    Toggle(isOn: Binding(get: { isOn }, set: { _ in action?() })) {
      HStack(spacing: 14) {
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .dsTextStyle(.bodyLSemibold)
            .foregroundStyle(isOn ? Color.ds.text.primary : Color.ds.text.secondary)
          if let detail {
            Text(detail)
              .dsTextStyle(.bodyS)
              .foregroundStyle(Color.ds.text.secondary)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)

        if showsDisclosure {
          Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.ds.text.tertiary)
            .frame(width: 20, height: 20)
            .accessibilityHidden(true)
        }
      }
    }
    .toggleStyle(.dsCheckbox)
    .allowsHitTesting(action != nil)
    .padding(.vertical, CGFloat.ds.spacing.m)
    .overlay(alignment: .top) {
      Rectangle()
        .fill(Color.ds.card.border)
        .frame(height: CGFloat.ds.border.hairline)
    }
  }
}

#Preview("Equipment row") {
  VStack(spacing: 0) {
    DSEquipmentRow("Rower", detail: "1 · Concept2", isOn: true, showsDisclosure: true) {}
    DSEquipmentRow("Sled", detail: "Push & pull · 1", isOn: true, showsDisclosure: true) {}
    DSEquipmentRow("SkiErg", detail: "Not in this gym", isOn: false, showsDisclosure: true) {}
    DSEquipmentRow("Kettlebells", isOn: true) {}
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
