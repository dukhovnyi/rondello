import SwiftUI

/// A color token that resolves against the environment's theme and color scheme at render time.
///
/// It is a `ShapeStyle`, so it works anywhere a style is accepted:
/// `.foregroundStyle(Color.ds.text.primary)`, `.background(Color.ds.bg.canvas)`,
/// `.fill(Color.ds.button.primary.bg)`, `.stroke(Color.ds.border.default)`.
public struct DSColorToken: ShapeStyle, Sendable {
  let color: @Sendable (DSColors) -> Color

  public init(_ color: @escaping @Sendable (DSColors) -> Color) {
    self.color = color
  }

  /// The concrete color for an explicit set of tokens.
  public func color(in colors: DSColors) -> Color {
    color(colors)
  }

  public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    color(environment.dsColors).resolve(in: environment)
  }
}
