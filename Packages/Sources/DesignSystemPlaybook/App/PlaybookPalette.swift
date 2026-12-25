import DesignSystem

/// Palettes the Playbook can switch between.
public enum PlaybookPalette: String, CaseIterable, Identifiable, Sendable {
  case ronda
  case ocean

  public var id: Self { self }

  public var title: String {
    switch self {
    case .ronda: "Rondello"
    case .ocean: "Ocean"
    }
  }

  public var theme: DSTheme {
    switch self {
    case .ronda: .ronda
    case .ocean: Self.oceanTheme
    }
  }

  private static let oceanTheme = DSTheme(palette: .ocean)
}
