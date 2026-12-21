/// Onboarding steps that collect data, in the order they are shown ("1/7" … "7/7").
/// The welcome and value pages are not steps: they collect nothing.
///
/// Raw values are persisted: rename a case only together with a migration.
public enum OnboardingStep: String, CaseIterable, Codable, Sendable {
  case goal
  case startingPoint
  case schedule
  case limitations
  case gym
  case equipment
  case baselineTests

  /// 1-based position, as shown in the progress header.
  public var number: Int {
    (Self.allCases.firstIndex(of: self) ?? 0) + 1
  }
}
