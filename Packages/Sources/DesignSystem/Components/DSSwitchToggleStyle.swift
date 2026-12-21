import SwiftUI

/// Figma `Switch`: 51×31 track, red when on. Label on the leading side.
///
/// `Toggle("Reminders", isOn: $isOn).toggleStyle(.dsSwitch)`
public struct DSSwitchToggleStyle: ToggleStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    DSSwitchBody(configuration: configuration)
  }
}

public extension ToggleStyle where Self == DSSwitchToggleStyle {
  static var dsSwitch: DSSwitchToggleStyle { DSSwitchToggleStyle() }
}

private struct DSSwitchBody: View {
  let configuration: ToggleStyleConfiguration
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dsTheme) private var theme

  var body: some View {
    Button {
      withAnimation(reduceMotion ? nil : .snappy(duration: 0.2)) { configuration.isOn.toggle() }
    } label: {
      HStack(spacing: CGFloat.ds.spacing.m) {
        configuration.label
          .dsTextStyle(.bodyL)
          .foregroundStyle(Color.ds.text.primary)
          .frame(maxWidth: .infinity, alignment: .leading)
        track
      }
      .frame(minHeight: CGFloat.ds.size.hitTarget)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .dsDisabledAppearance()
    .accessibilityRepresentation {
      Toggle(isOn: configuration.$isOn) { configuration.label }
    }
  }

  private var track: some View {
    Capsule(style: .circular)
      .fill(configuration.isOn ? Color.ds.control.on : Color.ds.control.off)
      .frame(width: 51, height: 31)
      .overlay(alignment: configuration.isOn ? .trailing : .leading) {
        Circle()
          .fill(Color.ds.control.knob)
          .frame(width: 27, height: 27)
          .shadow(color: theme.palette.scrim.opacity(0.15), radius: 3, y: 2)
          .padding(2)
      }
  }
}

#Preview("Switch") {
  @Previewable @State var on = true
  @Previewable @State var off = false
  VStack {
    Toggle("Reminders", isOn: $on).toggleStyle(.dsSwitch)
    Toggle("Return mode", isOn: $off).toggleStyle(.dsSwitch)
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
