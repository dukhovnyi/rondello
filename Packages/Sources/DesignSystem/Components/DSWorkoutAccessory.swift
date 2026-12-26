import SwiftUI

/// Figma `Workout Accessory`: a workout is going on, seen from another tab.
/// Has no background: the system puts it on Liquid Glass above the tab bar.
public struct DSWorkoutAccessory: View {
  private let title: LocalizedStringKey
  private let message: LocalizedStringKey
  private let timer: Text
  private let action: () -> Void

  /// - Parameter timer: Usually `Text(startedAt, style: .timer)`.
  public init(title: LocalizedStringKey, message: LocalizedStringKey, timer: Text, action: @escaping () -> Void) {
    self.title = title
    self.message = message
    self.timer = timer
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      HStack(spacing: CGFloat.ds.spacing.m) {
        Circle()
          .fill(Color.ds.brand.primary)
          .frame(width: 8, height: 8)
        VStack(alignment: .leading, spacing: 1) {
          Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.ds.text.primary)
          Text(message)
            .font(.system(size: 11))
            .foregroundStyle(Color.ds.text.secondary)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
        timer
          .font(.system(size: 17, weight: .bold).monospacedDigit())
          .foregroundStyle(Color.ds.text.primary)
          .lineLimit(1)
          .multilineTextAlignment(.trailing)
          .fixedSize()
      }
      .padding(.horizontal, CGFloat.ds.spacing.l)
      .frame(maxHeight: .infinity)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text("Workout in progress") + Text(verbatim: ", ") + Text(title))
    .accessibilityValue(timer)
    .accessibilityHint(Text("Opens Today"))
    .accessibilityAddTraits(.isButton)
    .accessibilityAction { action() }
    // The strip has a fixed height, like the tab bar: long-press shows the text large instead.
    .accessibilityShowsLargeContentViewer { Text(title) }
  }
}

#Preview("Workout accessory") {
  DSWorkoutAccessory(
    title: "Engine & Strength", message: "Block 2 of 4 · Upper-body superset", timer: Text(verbatim: "12:34")
  ) {}
  .frame(height: 48)
  .background(Color.ds.bg.surface, in: Capsule())
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
