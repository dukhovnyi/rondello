import DesignSystem

/// Palettes the Playbook can switch between.
public enum PlaybookPalette: String, CaseIterable, Identifiable, Sendable {
  case rondello
  case ocean

  public var id: Self { self }

  public var title: String {
    switch self {
    case .rondello: "Rondello"
    case .ocean: "Ocean"
    }
  }

  public var theme: DSTheme {
    switch self {
    case .rondello: .rondello
    case .ocean: Self.oceanTheme
    }
  }

  private static let oceanTheme = DSTheme(palette: .ocean)
}
