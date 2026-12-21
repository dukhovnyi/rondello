/// How long a returning athlete was away. Drives return mode. Raw values are persisted.
public enum BreakLength: String, CaseIterable, Codable, Sendable {
  case underSixMonths
  case sixToTwentyFourMonths
  case overTwoYears
}
