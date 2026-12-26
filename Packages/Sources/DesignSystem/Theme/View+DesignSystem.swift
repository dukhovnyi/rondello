import SwiftUI

public extension View {
  /// Installs the design system at the root of a view hierarchy (call once, in the app's `WindowGroup`).
  ///
  /// - Parameters:
  ///   - theme: Palette and light/dark mapping. Swap it to restyle the app.
  ///   - appearance: Force light or dark, or follow the system.
  func designSystem(theme: DSTheme = .rondello, appearance: DSAppearance = .system) -> some View {
    modifier(DSDesignSystemModifier(theme: theme, appearance: appearance))
  }
}

private struct DSDesignSystemModifier: ViewModifier {
  let theme: DSTheme
  let appearance: DSAppearance

  func body(content: Content) -> some View {
    let themed = content
      .environment(\.dsTheme, theme)
      .tint(Color.ds.brand.primary)
    if let scheme = appearance.colorScheme {
      // Environment: tokens switch immediately for this subtree.
      // Preference: system chrome (status bar, navigation bar, sheets) follows.
      themed
        .environment(\.colorScheme, scheme)
        .preferredColorScheme(scheme)
    } else {
      // `.system` sets no preference, so it never overrides a nested forced appearance.
      themed
    }
  }
}
