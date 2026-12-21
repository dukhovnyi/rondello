import SwiftUI

/// The semantic layer (Figma `Semantic` collection): roles, resolved for one appearance.
public struct DSSemanticColors: Sendable, Equatable {
  public struct Background: Sendable, Equatable {
    public var canvas, surface, sunken, inverse: Color
  }
  public struct Text: Sendable, Equatable {
    public var primary, secondary, tertiary, inverse, onPrimary, onSecondary, brand: Color
  }
  public struct Border: Sendable, Equatable {
    public var `default`, strong: Color
  }
  public struct Brand: Sendable, Equatable {
    public var primary, primaryPressed, secondary, secondaryPressed, dark: Color
  }
  public struct Category: Sendable, Equatable {
    public var strength, metcon, engine: Color
  }
  public struct State: Sendable, Equatable {
    public var success, warning, danger: Color
  }
  public struct Tint: Sendable, Equatable {
    public var primary, secondary, info, success: Color
  }
  public struct Overlay: Sendable, Equatable {
    public var scrim: Color
  }

  public var bg: Background
  public var text: Text
  public var border: Border
  public var brand: Brand
  public var category: Category
  public var state: State
  public var tint: Tint
  public var overlay: Overlay
}

public extension DSSemanticColors {
  /// Figma `Semantic` collection, mode `Light`. Aliases mirror Figma 1:1.
  static func light(_ p: DSPalette) -> DSSemanticColors {
    let n = p.neutral
    return DSSemanticColors(
      bg: Background(canvas: n.s25, surface: n.s0, sunken: n.s100, inverse: n.s900),
      text: Text(
        primary: n.s900, secondary: n.s600, tertiary: n.s400, inverse: n.s0,
        onPrimary: n.s0, onSecondary: n.s900, brand: p.primary.s600
      ),
      border: Border(default: n.s200, strong: n.s900),
      brand: Brand(
        primary: p.primary.s500, primaryPressed: p.primary.s600,
        secondary: p.secondary.s400, secondaryPressed: p.secondary.s500,
        dark: n.s900
      ),
      category: Category(strength: n.s900, metcon: p.secondary.s400, engine: p.primary.s500),
      state: State(success: p.success.s500, warning: p.secondary.s600, danger: p.primary.s700),
      tint: Tint(primary: p.primary.s50, secondary: p.secondary.s100, info: n.s50, success: p.success.s50),
      overlay: Overlay(scrim: p.scrim.opacity(0.45))
    )
  }

  /// Dark appearance. **Proposal**: Figma has no `Dark` mode yet; replace when it is designed.
  ///
  /// Rule of thumb used: surfaces step up from `neutral/900`, text and "ink" roles invert,
  /// brand hues stay, danger/brand text lighten for contrast, tints use the darkest stops.
  static func dark(_ p: DSPalette) -> DSSemanticColors {
    let n = p.neutral
    return DSSemanticColors(
      bg: Background(canvas: n.s900, surface: n.s850, sunken: n.s800, inverse: n.s25),
      text: Text(
        primary: n.s25, secondary: n.s400, tertiary: n.s600, inverse: n.s900,
        onPrimary: n.s0, onSecondary: n.s900, brand: p.primary.s400
      ),
      border: Border(default: n.s700, strong: n.s25),
      brand: Brand(
        primary: p.primary.s500, primaryPressed: p.primary.s400,
        secondary: p.secondary.s400, secondaryPressed: p.secondary.s300,
        dark: n.s25
      ),
      category: Category(strength: n.s25, metcon: p.secondary.s400, engine: p.primary.s500),
      state: State(success: p.success.s500, warning: p.secondary.s400, danger: p.primary.s400),
      tint: Tint(primary: p.primary.s900, secondary: p.secondary.s900, info: n.s800, success: p.success.s900),
      overlay: Overlay(scrim: p.scrim.opacity(0.6))
    )
  }
}
