import SwiftUI

/// Figma `Session Row`: a part of the running workout. The list keeps the order of the plan;
/// the current part's details open right under its row.
/// The circle changes done / not done; the rest of the row is a separate button.
public struct DSSessionRow: View {
  public enum Status: Hashable, Sendable, CaseIterable {
    case done, current, next, skipped
  }

  private let title: LocalizedStringKey
  private let value: LocalizedStringKey
  private let status: Status
  private let hint: LocalizedStringKey
  private let onToggle: () -> Void
  private let onTap: () -> Void

  /// - Parameter hint: What a tap on the row does, for VoiceOver.
  public init(
    _ title: LocalizedStringKey,
    value: LocalizedStringKey,
    status: Status,
    hint: LocalizedStringKey,
    onToggle: @escaping () -> Void,
    onTap: @escaping () -> Void
  ) {
    self.title = title
    self.value = value
    self.status = status
    self.hint = hint
    self.onToggle = onToggle
    self.onTap = onTap
  }

  public var body: some View {
    HStack(spacing: 0) {
      Button(action: onToggle) {
        mark
          .frame(width: 52)
          .frame(minHeight: 52, maxHeight: .infinity)
          .contentShape(Rectangle())
      }
      .accessibilityLabel(Text(title))
      .accessibilityValue(status == .done ? Text("Done") : Text("Not done"))
      .accessibilityHint(Text("Changes whether it is done"))
      Button(action: onTap) {
        HStack(spacing: CGFloat.ds.spacing.m) {
          Text(title)
            .dsTextStyle(isToDo ? .bodyMSemibold : .bodyM)
            .foregroundStyle(isToDo ? Color.ds.text.primary : Color.ds.text.secondary)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
          Text(status == .skipped ? "Skipped" : value)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
          Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.ds.icon.muted)
            .accessibilityHidden(true)
        }
        .padding(.vertical, CGFloat.ds.spacing.s)
        .padding(.trailing, CGFloat.ds.spacing.l)
        .frame(minHeight: 52, maxHeight: .infinity)
        .contentShape(Rectangle())
      }
      .accessibilityValue(status == .current ? Text("Now") : Text(verbatim: ""))
      .accessibilityHint(Text(hint))
    }
    .buttonStyle(.plain)
    .fixedSize(horizontal: false, vertical: true)
  }

  private var isToDo: Bool { status == .current || status == .next }

  private var mark: some View {
    ZStack {
      switch status {
      case .done:
        Circle().fill(Color.ds.tint.success)
        Image(systemName: "checkmark")
          .font(.system(size: 12, weight: .bold))
          .foregroundStyle(Color.ds.state.success)
      case .current:
        Circle().strokeBorder(Color.ds.text.brand, lineWidth: CGFloat.ds.border.emphasis)
        Circle().fill(Color.ds.text.brand).frame(width: 10, height: 10)
      case .next, .skipped:
        Circle().strokeBorder(Color.ds.control.border, lineWidth: CGFloat.ds.border.emphasis)
      }
    }
    .frame(width: 24, height: 24)
  }
}

#Preview("Session rows") {
  DSCard(padding: 0) {
    VStack(spacing: 0) {
      ForEach(DSSessionRow.Status.allCases, id: \.self) { status in
        DSSessionRow("Warm-up", value: "8 min", status: status, hint: "Opens details", onToggle: {}, onTap: {})
      }
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
