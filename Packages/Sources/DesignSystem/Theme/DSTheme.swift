import SwiftUI

/// A complete theme: a palette plus how it maps to semantic roles in light and dark.
///
/// Both appearances are resolved once at init, so token lookups during rendering are cheap.
///
/// ```swift
/// // Quick palette change for the whole app:
/// RootView().designSystem(theme: DSTheme(palette: .ocean))
///
/// // Restyle one role without touching the palette:
/// var theme = DSTheme(palette: .rondello) { palette in
///   var colors = DSSemanticColors.light(palette)
///   colors.brand.primary = palette.secondary.s500
///   return colors
/// }
/// ```
public struct DSTheme: Sendable, Equatable {
  public let palette: DSPalette
  public let light: DSColors
  public let dark: DSColors

  public init(
    palette: DSPalette,
    light: (DSPalette) -> DSSemanticColors = DSSemanticColors.light,
    dark: (DSPalette) -> DSSemanticColors = DSSemanticColors.dark
  ) {
    self.palette = palette
    self.light = DSColors(semantic: light(palette))
    self.dark = DSColors(semantic: dark(palette))
  }

  /// The tokens for one appearance.
  public func colors(for colorScheme: ColorScheme) -> DSColors {
    colorScheme == .dark ? dark : light
  }
}

public extension DSTheme {
  /// Default Rondello theme.
  static let rondello = DSTheme(palette: .rondello)
}
