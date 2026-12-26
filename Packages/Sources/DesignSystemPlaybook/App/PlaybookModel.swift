import DesignSystem
import Observation
import SwiftUI

/// State of the Playbook app: navigation and the preview settings applied to every page.
@MainActor
@Observable
public final class PlaybookModel {
  public var path: [PlaybookPage]
  public var isSettingsPresented = false

  public var palette: PlaybookPalette
  public var appearance: DSAppearance
  public var dynamicTypeSize: DynamicTypeSize
  /// Renders every state section twice, in light and in dark, regardless of `appearance`.
  public var comparesAppearances: Bool

  public init(
    path: [PlaybookPage] = [],
    palette: PlaybookPalette = .rondello,
    appearance: DSAppearance = .system,
    dynamicTypeSize: DynamicTypeSize = .large,
    comparesAppearances: Bool = false
  ) {
    self.path = path
    self.palette = palette
    self.appearance = appearance
    self.dynamicTypeSize = dynamicTypeSize
    self.comparesAppearances = comparesAppearances
  }

  public var theme: DSTheme { palette.theme }

  /// True when any setting differs from the defaults.
  public var hasCustomSettings: Bool {
    palette != .rondello || appearance != .system || dynamicTypeSize != .large || comparesAppearances
  }

  public func pageTapped(_ page: PlaybookPage) {
    path.append(page)
  }

  public func settingsButtonTapped() {
    isSettingsPresented = true
  }

  public func settingsDoneButtonTapped() {
    isSettingsPresented = false
  }

  public func resetSettingsButtonTapped() {
    palette = .rondello
    appearance = .system
    dynamicTypeSize = .large
    comparesAppearances = false
  }
}
