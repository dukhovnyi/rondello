/// Signs that rule out any training today. Raw values are persisted.
public enum WarningSign: String, CaseIterable, Codable, Sendable {
  case chestPain, dizziness, fever
}
