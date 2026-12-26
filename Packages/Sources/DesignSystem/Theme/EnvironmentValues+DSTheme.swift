import SwiftUI

public extension EnvironmentValues {
  /// The active design-system theme. Set it once at the root with `.designSystem(theme:appearance:)`.
  @Entry var dsTheme: DSTheme = .rondello

  /// Tokens of the active theme for the current color scheme.
  /// Use when an API needs a concrete `Color` (shadows, `Canvas`, UIKit bridges):
  /// `@Environment(\.dsColors) private var colors`.
  var dsColors: DSColors {
    dsTheme.colors(for: colorScheme)
  }
}
