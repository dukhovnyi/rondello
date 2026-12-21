/// Onboarding screens in the order they are shown.
///
/// Raw values are persisted: rename a case only together with a migration.
public enum OnboardingStep: String, CaseIterable, Codable, Sendable {
  case goal
  case startingPoint
  case schedule
  case limitations
  case baselineTests
}
