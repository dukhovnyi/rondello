import SwiftUI

/// User-selectable appearance. `system` follows the device setting.
public enum DSAppearance: String, CaseIterable, Identifiable, Sendable {
  case system
  case light
  case dark

  public var id: Self { self }

  /// The value for `.preferredColorScheme(_:)`; `nil` follows the system.
  public var colorScheme: ColorScheme? {
    switch self {
    case .system: nil
    case .light: .light
    case .dark: .dark
    }
  }

  public var title: String {
    switch self {
    case .system: "System"
    case .light: "Light"
    case .dark: "Dark"
    }
  }
}
