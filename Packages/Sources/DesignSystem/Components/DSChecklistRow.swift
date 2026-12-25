import SwiftUI

/// Figma Today `Step`: one numbered step of a short setup list.
/// Stack rows in a `DSCard(padding: 0)`; every row but the first shows a divider.
public struct DSChecklistRow: View {
  public enum Status: String, CaseIterable, Sendable {
    case done, current, upcoming
  }

  private let number: Int
  private let title: LocalizedStringKey
  private let detail: LocalizedStringKey
  private let status: Status
  private let showsDivider: Bool

  public init(
    _ number: Int,
    title: LocalizedStringKey,
    detail: LocalizedStringKey,
    status: Status,
    showsDivider: Bool = true
  ) {
    self.number = number
    self.title = title
    self.detail = detail
    self.status = status
    self.showsDivider = showsDivider
  }

  public var body: some View {
    HStack(spacing: CGFloat.ds.spacing.m) {
      marker
        .frame(width: 28, height: 28)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(status == .upcoming ? Color.ds.text.secondary : Color.ds.text.primary)
        Text(detail)
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      if status == .done {
        DSTag("Done", kind: .success)
          .fixedSize()
      }
    }
    .padding(.horizontal, CGFloat.ds.spacing.l)
    .padding(.vertical, CGFloat.ds.spacing.m)
    .overlay(alignment: .top) {
      if showsDivider {
        Rectangle()
          .fill(Color.ds.card.border)
          .frame(height: CGFloat.ds.border.hairline)
      }
    }
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder private var marker: some View {
    switch status {
    case .done:
      Image(systemName: "checkmark")
        .font(.system(size: 12, weight: .bold))
        .foregroundStyle(Color.ds.text.primary)
        .frame(width: 28, height: 28)
        .background(Circle().fill(Color.ds.tint.success))
    case .current:
      numberText
        .foregroundStyle(Color.ds.text.inverse)
        .background(Circle().fill(Color.ds.brand.dark))
    case .upcoming:
      numberText
        .foregroundStyle(Color.ds.text.secondary)
        .overlay(Circle().strokeBorder(Color.ds.border.strong, lineWidth: CGFloat.ds.border.emphasis))
    }
  }

  private var numberText: some View {
    Text(verbatim: "\(number)")
      .dsTextStyle(.bodyS)
      .minimumScaleFactor(0.5)
      .frame(width: 28, height: 28)
  }
}

#Preview("Checklist rows") {
  DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
    VStack(spacing: 0) {
      DSChecklistRow(1, title: "Goal & schedule", detail: "Hybrid · 4 days a week", status: .done, showsDivider: false)
      DSChecklistRow(2, title: "Add your gym", detail: "Tick the equipment you have", status: .current)
      DSChecklistRow(3, title: "Baseline tests", detail: "Optional", status: .upcoming)
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
