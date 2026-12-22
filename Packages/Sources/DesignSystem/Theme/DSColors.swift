import SwiftUI

/// Every color token a view may use, resolved for one appearance:
/// the semantic layer plus the component layer (Figma `Component` collection).
///
/// Features read these through `Color.ds` (a `ShapeStyle`) or `@Environment(\.dsColors)`.
public struct DSColors: Sendable, Equatable {
  public struct FgBg: Sendable, Equatable {
    public var fg, bg: Color
  }
  public struct Fill: Sendable, Equatable {
    public var bg: Color
  }
  public struct Button: Sendable, Equatable {
    public var primary, accent, yellow: FgBg
    public var outline: Outline
    public var ghost, destructive: Fg
    public var disabled: FgBg
    public struct Outline: Sendable, Equatable { public var fg, border: Color }
    public struct Fg: Sendable, Equatable { public var fg: Color }
  }
  public struct Chip: Sendable, Equatable {
    public var `default`: Default
    public var selected: FgBg
    public struct Default: Sendable, Equatable { public var fg, bg, border: Color }
  }
  public struct Control: Sendable, Equatable {
    public var on, off, border, check, knob: Color
  }
  public struct Checkbox: Sendable, Equatable {
    public var on: Color
    /// Code-only: checkmark on the checked box. Figma uses `control/check` (= `text/on-primary`),
    /// which stays white and disappears on the light box in dark mode.
    public var check: Color
  }
  public struct Field: Sendable, Equatable {
    public var bg, border, borderFocus, borderError, fg, placeholder, label, error: Color
  }
  public struct Card: Sendable, Equatable {
    public var bg, border, borderSelected, inverseBg: Color
  }
  public struct Progress: Sendable, Equatable {
    public var fill, track: Color
  }
  public struct TabBar: Sendable, Equatable {
    public var bg, border, active, inactive, indicator: Color
  }
  public struct Nav: Sendable, Equatable {
    public var fg, action: Color
  }
  public struct Banner: Sendable, Equatable {
    public var fg: Color
    /// Code-only: text on the yellow promo banner. Figma uses `banner/fg` (= `text/primary`),
    /// which becomes light in dark mode and unreadable on yellow.
    public var promoFg: Color
    public var info, warning, promo: Fill
    public var success: Success
    public struct Success: Sendable, Equatable { public var bg, icon: Color }
  }
  public struct Tag: Sendable, Equatable {
    public var strength, metcon, engine, neutral, success: FgBg
  }
  public struct Day: Sendable, Equatable {
    public var today: FgBg
    public var done, planned, rest: Dot
    public struct Dot: Sendable, Equatable { public var dot: Color }
  }
  public struct SetRow: Sendable, Equatable {
    public var current: Current
    public var done: Fill
    public struct Current: Sendable, Equatable { public var bg, ring: Color }
  }
  public struct Logo: Sendable, Equatable {
    public var mark, wordmark: Color
  }
  public struct Icon: Sendable, Equatable {
    public var `default`, muted: Color
  }
  public struct Segmented: Sendable, Equatable {
    public var bg, activeBg, activeFg, fg: Color
  }

  // MARK: Semantic
  public var bg: DSSemanticColors.Background
  public var text: DSSemanticColors.Text
  public var border: DSSemanticColors.Border
  public var brand: DSSemanticColors.Brand
  public var category: DSSemanticColors.Category
  public var state: DSSemanticColors.State
  public var tint: DSSemanticColors.Tint
  public var overlay: DSSemanticColors.Overlay

  // MARK: Component
  public var button: Button
  public var chip: Chip
  public var control: Control
  public var checkbox: Checkbox
  public var field: Field
  public var card: Card
  public var progress: Progress
  public var tabbar: TabBar
  public var nav: Nav
  public var banner: Banner
  public var tag: Tag
  public var day: Day
  public var set: SetRow
  public var logo: Logo
  public var icon: Icon
  public var segmented: Segmented
}

public extension DSColors {
  /// Builds the component layer from semantic roles. Aliases mirror the Figma `Component` collection 1:1
  /// (except `banner.promoFg`, see its doc comment).
  init(semantic s: DSSemanticColors) {
    bg = s.bg; text = s.text; border = s.border; brand = s.brand
    category = s.category; state = s.state; tint = s.tint; overlay = s.overlay

    button = Button(
      primary: FgBg(fg: s.text.inverse, bg: s.brand.dark),
      accent: FgBg(fg: s.text.onPrimary, bg: s.brand.primary),
      yellow: FgBg(fg: s.text.onSecondary, bg: s.brand.secondary),
      outline: Button.Outline(fg: s.text.primary, border: s.border.strong),
      ghost: Button.Fg(fg: s.text.primary),
      destructive: Button.Fg(fg: s.state.danger),
      disabled: FgBg(fg: s.text.tertiary, bg: s.bg.sunken)
    )
    chip = Chip(
      default: Chip.Default(fg: s.text.primary, bg: s.bg.surface, border: s.border.default),
      selected: FgBg(fg: s.text.inverse, bg: s.bg.inverse)
    )
    control = Control(
      on: s.brand.primary, off: s.bg.sunken, border: s.border.default,
      // Figma aliases `control/knob` to `bg/surface`; code uses `text/on-primary` (same #FFFFFF in light)
      // so the knob stays white on the dark track in dark mode, as on iOS.
      check: s.text.onPrimary, knob: s.text.onPrimary
    )
    checkbox = Checkbox(on: s.bg.inverse, check: s.text.inverse)
    field = Field(
      bg: s.bg.surface, border: s.border.default, borderFocus: s.brand.primary,
      borderError: s.state.danger, fg: s.text.primary, placeholder: s.text.tertiary,
      label: s.text.secondary, error: s.state.danger
    )
    card = Card(
      bg: s.bg.surface, border: s.border.default, borderSelected: s.border.strong, inverseBg: s.bg.inverse
    )
    // Figma `Onboarding Header` fills done segments with bg/inverse.
    progress = Progress(fill: s.bg.inverse, track: s.border.default)
    tabbar = TabBar(
      bg: s.bg.surface, border: s.border.default, active: s.text.primary,
      inactive: s.text.tertiary, indicator: s.brand.primary
    )
    nav = Nav(fg: s.text.primary, action: s.text.brand)
    banner = Banner(
      fg: s.text.primary,
      promoFg: s.text.onSecondary,
      info: Fill(bg: s.tint.info),
      warning: Fill(bg: s.tint.secondary),
      promo: Fill(bg: s.brand.secondary),
      success: Banner.Success(bg: s.tint.success, icon: s.state.success)
    )
    tag = Tag(
      strength: FgBg(fg: s.text.inverse, bg: s.category.strength),
      metcon: FgBg(fg: s.text.onSecondary, bg: s.category.metcon),
      engine: FgBg(fg: s.text.onPrimary, bg: s.category.engine),
      neutral: FgBg(fg: s.text.secondary, bg: s.bg.sunken),
      success: FgBg(fg: s.text.inverse, bg: s.state.success)
    )
    day = Day(
      today: FgBg(fg: s.text.onPrimary, bg: s.brand.primary),
      done: Day.Dot(dot: s.state.success),
      planned: Day.Dot(dot: s.text.primary),
      rest: Day.Dot(dot: s.border.default)
    )
    set = SetRow(
      current: SetRow.Current(bg: s.tint.primary, ring: s.brand.primary),
      done: Fill(bg: s.state.success)
    )
    logo = Logo(mark: s.brand.primary, wordmark: s.text.primary)
    icon = Icon(default: s.text.primary, muted: s.text.tertiary)
    segmented = Segmented(
      bg: s.bg.sunken, activeBg: s.bg.surface, activeFg: s.text.primary, fg: s.text.secondary
    )
  }
}
