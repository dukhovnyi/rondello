import SwiftUI

/// Figma `Onboarding Header`: back chevron, segmented progress and an "n/total" counter.
public struct DSProgressHeader: View {
  let step: Int
  let total: Int
  private let onBack: (() -> Void)?

  /// - Parameters:
  ///   - step: Current step, 1-based. Clamped to `0...total`.
  ///   - total: Number of steps (at least 1).
  ///   - onBack: Back action; the chevron is hidden when `nil`.
  public init(step: Int, total: Int, onBack: (() -> Void)? = nil) {
    let total = max(total, 1)
    self.total = total
    self.step = min(max(step, 0), total)
    self.onBack = onBack
  }

  public var body: some View {
    HStack(spacing: 14) {
      if let onBack {
        Button(action: onBack) {
          Image(systemName: "chevron.left")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.ds.nav.fg)
            .frame(width: 24, height: 32)
            .contentShape(Rectangle().inset(by: -10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Back"))
      }

      HStack(spacing: CGFloat.ds.spacing.xs) {
        ForEach(0..<total, id: \.self) { index in
          Capsule(style: .circular)
            .fill(index < step ? Color.ds.progress.fill : Color.ds.progress.track)
            .frame(height: 4)
        }
      }
      .accessibilityElement()
      .accessibilityLabel(Text("Progress"))
      .accessibilityValue(Text("Step \(step) of \(total)"))

      Text(verbatim: "\(step)/\(total)")
        .dsLabelStyle()
        .monospacedDigit()
        .foregroundStyle(Color.ds.text.secondary)
        .accessibilityHidden(true)
    }
    .frame(minHeight: 32)
  }
}

#Preview("Progress header") {
  VStack(spacing: 20) {
    ForEach(1...7, id: \.self) { step in
      DSProgressHeader(step: step, total: 7) {}
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
