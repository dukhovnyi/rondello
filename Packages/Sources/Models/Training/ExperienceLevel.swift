/// Self-reported training experience. Raw values are persisted.
public enum ExperienceLevel: String, CaseIterable, Codable, Sendable {
  case new
  case some
  case experienced
}
