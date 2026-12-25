/// Raw values match `training-content.json` and are persisted.
public enum DoseUnit: String, CaseIterable, Codable, Sendable {
  case reps
  case meters = "m"
  case seconds = "sec"
  case calories = "cal"
}
