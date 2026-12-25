import SwiftUI

/// Figma `List Row` (settings): title and a trailing value. With an action it is a button with a chevron.
/// Stack rows in a `DSCard(padding: 0)`; every row but the first shows a divider.
public struct DSListRow: View {
  private let title: LocalizedStringKey
  private let value: String
  private let isDestructive: Bool
  private let showsDivider: Bool
  private let action: (() -> Void)?

  public init(
    _ title: LocalizedStringKey,
    value: String,
    showsDivider: Bool = true,
    action: (() -> Void)? = nil
  ) {
    self.title = title
    self.value = value
    self.isDestructive = false
    self.showsDivider = showsDivider
    self.action = action
  }

  /// Figma `List Row`, trailing = `Destructive`: red title, no value and no chevron.
  public init(destructive title: LocalizedStringKey, showsDivider: Bool = true, action: @escaping () -> Void) {
    self.title = title
    self.value = ""
    self.isDestructive = true
    self.showsDivider = showsDivider
    self.action = action
  }

  public var body: some View {
    if let action {
      Button(action: action) { row }
        .buttonStyle(DSListRowButtonStyle())
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(verbatim: value))
    } else {
      row
        .accessibilityElement(children: .combine)
    }
  }

  private var row: some View {
    HStack(spacing: 10) {
      HStack(alignment: .firstTextBaseline, spacing: 10) {
        Text(title)
          .foregroundStyle(isDestructive ? Color.ds.state.danger : Color.ds.text.primary)
        Spacer(minLength: 0)
        Text(verbatim: value)
          .foregroundStyle(Color.ds.text.secondary)
          .multilineTextAlignment(.trailing)
      }
      .dsTextStyle(.bodyM)
      if action != nil, !isDestructive {
        Image(systemName: "chevron.right")
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(Color.ds.text.tertiary)
          .frame(width: 18, height: 18)
      }
    }
    .padding(.horizontal, CGFloat.ds.spacing.l)
    .padding(.vertical, 14)
    .overlay(alignment: .top) {
      if showsDivider {
        Rectangle()
          .fill(Color.ds.card.border)
          .frame(height: CGFloat.ds.border.hairline)
      }
    }
    .contentShape(Rectangle())
  }
}

private struct DSListRowButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .opacity(configuration.isPressed ? 0.6 : 1)
  }
}

#Preview("List rows") {
  DSCard(padding: 0) {
    VStack(spacing: 0) {
      DSListRow("Goal", value: "Hybrid", showsDivider: false) {}
      DSListRow("Schedule", value: "4 × 60 min")
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
