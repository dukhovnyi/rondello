import SwiftUI

extension View {
  /// Dims a control when `isEnabled` is false. Figma has no disabled state for chips, toggles and
  /// fields yet; without this they look identical when disabled.
  func dsDisabledAppearance() -> some View {
    modifier(DSDisabledAppearance())
  }
}

private struct DSDisabledAppearance: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled

  func body(content: Content) -> some View {
    content.opacity(isEnabled ? 1 : 0.4)
  }
}
