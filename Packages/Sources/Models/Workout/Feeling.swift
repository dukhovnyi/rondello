/// Answer to "How do you feel today?". Raw values are persisted.
public enum Feeling: String, CaseIterable, Codable, Sendable {
  case good, okay, notGreat
}
