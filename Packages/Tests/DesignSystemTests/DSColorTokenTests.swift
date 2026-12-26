import SwiftUI
import Testing
@testable import DesignSystem

@Suite struct DSColorTokenTests {
  private func environment(_ scheme: ColorScheme, theme: DSTheme = .rondello) -> EnvironmentValues {
    var environment = EnvironmentValues()
    environment.colorScheme = scheme
    environment.dsTheme = theme
    return environment
  }

  @Test func pathReachesTheSameTokenAsAKeyPath() {
    let colors = DSTheme.rondello.light
    #expect(Color.ds.text.primary.color(in: colors) == colors.text.primary)
    #expect(Color.ds.button.primary.bg.color(in: colors) == colors.button.primary.bg)
    #expect(Color.ds.chip.default.border.color(in: colors) == colors.chip.default.border)
  }

  @Test(arguments: [ColorScheme.light, .dark])
  func tokenResolvesForEnvironmentColorScheme(scheme: ColorScheme) {
    let environment = environment(scheme)
    let expected = DSTheme.rondello.colors(for: scheme).bg.canvas.resolve(in: environment)
    #expect(Color.ds.bg.canvas.resolve(in: environment) == expected)
  }

  @Test func tokenResolvesForEnvironmentTheme() {
    let theme = DSTheme(palette: .ocean)
    let environment = environment(.light, theme: theme)
    #expect(Color.ds.brand.primary.resolve(in: environment) == theme.light.brand.primary.resolve(in: environment))
    #expect(Color.ds.brand.primary.resolve(in: environment) != DSTheme.rondello.light.brand.primary.resolve(in: environment))
  }

  @Test func dsColorsEnvironmentValueFollowsScheme() {
    #expect(environment(.dark).dsColors == DSTheme.rondello.dark)
    #expect(environment(.light).dsColors == DSTheme.rondello.light)
  }

  @Test(arguments: [
    (DSAppearance.system, ColorScheme?.none),
    (.light, .light),
    (.dark, .dark),
  ])
  func appearanceMapsToPreferredColorScheme(appearance: DSAppearance, expected: ColorScheme?) {
    #expect(appearance.colorScheme == expected)
  }
}
