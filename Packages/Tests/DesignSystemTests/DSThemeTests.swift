import SwiftUI
import Testing
@testable import DesignSystem

@Suite struct DSThemeTests {
  /// Light tokens must equal the resolved values of the Figma variables (Semantic + Component, mode Light).
  @Test(arguments: [
    ("bg/canvas", \DSColors.bg.canvas, 0xF3F3F1),
    ("bg/surface", \DSColors.bg.surface, 0xFFFFFF),
    ("bg/inverse", \DSColors.bg.inverse, 0x141414),
    ("text/primary", \DSColors.text.primary, 0x141414),
    ("text/secondary", \DSColors.text.secondary, 0x6B6B67),
    ("text/inverse", \DSColors.text.inverse, 0xFFFFFF),
    ("border/default", \DSColors.border.default, 0xDEDED9),
    ("brand/primary", \DSColors.brand.primary, 0xD7261E),
    ("brand/secondary", \DSColors.brand.secondary, 0xFFC533),
    ("brand/dark", \DSColors.brand.dark, 0x141414),
    ("state/success", \DSColors.state.success, 0x16A66A),
    ("state/danger", \DSColors.state.danger, 0x951812),
    ("button/primary/bg", \DSColors.button.primary.bg, 0x141414),
    ("button/primary/fg", \DSColors.button.primary.fg, 0xFFFFFF),
    ("button/accent/bg", \DSColors.button.accent.bg, 0xD7261E),
    ("button/yellow/fg", \DSColors.button.yellow.fg, 0x141414),
    ("button/destructive/fg", \DSColors.button.destructive.fg, 0x951812),
    ("button/disabled/bg", \DSColors.button.disabled.bg, 0xE8E8E4),
    ("button/disabled/fg", \DSColors.button.disabled.fg, 0xA3A39F),
    ("chip/selected/bg", \DSColors.chip.selected.bg, 0x141414),
    ("control/on", \DSColors.control.on, 0xD7261E),
    ("control/off", \DSColors.control.off, 0xE8E8E4),
    ("checkbox/on", \DSColors.checkbox.on, 0x141414),
    ("field/border-focus", \DSColors.field.borderFocus, 0xD7261E),
    ("field/border-error", \DSColors.field.borderError, 0x951812),
    ("field/placeholder", \DSColors.field.placeholder, 0xA3A39F),
    ("progress/fill", \DSColors.progress.fill, 0x141414),
    ("progress/track", \DSColors.progress.track, 0xDEDED9),
    ("banner/info/bg", \DSColors.banner.info.bg, 0xEDEDEA),
    ("banner/success/bg", \DSColors.banner.success.bg, 0xE6F6EE),
    ("banner/warning/bg", \DSColors.banner.warning.bg, 0xFFEDC2),
    ("banner/promo/bg", \DSColors.banner.promo.bg, 0xFFC533),
    ("tag/metcon/bg", \DSColors.tag.metcon.bg, 0xFFC533),
    ("tag/engine/bg", \DSColors.tag.engine.bg, 0xD7261E),
    ("tag/neutral/fg", \DSColors.tag.neutral.fg, 0x6B6B67),
    ("logo/mark", \DSColors.logo.mark, 0xD7261E),
  ] as [(String, KeyPath<DSColors, Color> & Sendable, UInt32)])
  func lightTokensMatchFigma(name: String, token: KeyPath<DSColors, Color> & Sendable, hex: UInt32) {
    #expect(DSTheme.ronda.light[keyPath: token] == Color(hex: hex), "\(name)")
  }

  @Test func colorsForSchemePicksMatchingAppearance() {
    let theme = DSTheme.ronda
    #expect(theme.colors(for: .light) == theme.light)
    #expect(theme.colors(for: .dark) == theme.dark)
  }

  @Test func darkModeInvertsInkRoles() {
    let dark = DSTheme.ronda.dark
    let neutral = DSPalette.ronda.neutral
    #expect(dark.bg.canvas == neutral.s900)
    #expect(dark.text.primary == neutral.s25)
    // The black CTA becomes a light block with dark text.
    #expect(dark.button.primary.bg == neutral.s25)
    #expect(dark.button.primary.fg == neutral.s900)
    // Brand hue stays the same in both appearances.
    #expect(dark.brand.primary == DSTheme.ronda.light.brand.primary)
  }

  @Test func checkedControlsStayReadableInDark() {
    let dark = DSTheme.ronda.dark
    #expect(dark.checkbox.check != dark.checkbox.on)
    #expect(dark.control.knob == DSPalette.ronda.neutral.s0)
  }

  @Test func promoBannerTextStaysDarkOnYellowInBothAppearances() {
    #expect(DSTheme.ronda.light.banner.promoFg == DSPalette.ronda.neutral.s900)
    #expect(DSTheme.ronda.dark.banner.promoFg == DSPalette.ronda.neutral.s900)
  }

  @Test func swappingPaletteRestylesEveryLayer() {
    let ocean = DSTheme(palette: .ocean)
    #expect(ocean.light.brand.primary == DSPalette.ocean.primary.s500)
    #expect(ocean.light.button.accent.bg == DSPalette.ocean.primary.s500)
    #expect(ocean.light.control.on == DSPalette.ocean.primary.s500)
    #expect(ocean.light.tag.metcon.bg == DSPalette.ocean.secondary.s400)
    #expect(ocean.light.brand.primary != DSTheme.ronda.light.brand.primary)
  }

  @Test func customSemanticMappingOverridesOneRole() {
    let theme = DSTheme(palette: .ronda) { palette in
      var colors = DSSemanticColors.light(palette)
      colors.brand.primary = palette.secondary.s500
      return colors
    }
    #expect(theme.light.brand.primary == DSPalette.ronda.secondary.s500)
    // Component aliases follow the semantic override.
    #expect(theme.light.button.accent.bg == DSPalette.ronda.secondary.s500)
    // Dark keeps the default mapping.
    #expect(theme.dark == DSTheme.ronda.dark)
  }
}
