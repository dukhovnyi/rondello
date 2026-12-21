/// Everything onboarding learns about how the user wants to train. One per user.
public struct TrainingProfile: Hashable, Codable, Sendable {
  public var goal: TrainingGoal?
  public var experience: ExperienceLevel?
  /// `nil` when the user is not coming back from a break.
  public var breakLength: BreakLength?
  public var schedule: TrainingSchedule
  public var limitations: Limitations
  public var baseline: BaselineTests

  public init(
    goal: TrainingGoal? = nil,
    experience: ExperienceLevel? = nil,
    breakLength: BreakLength? = nil,
    schedule: TrainingSchedule = TrainingSchedule(),
    limitations: Limitations = .none,
    baseline: BaselineTests = .notTested
  ) {
    self.goal = goal
    self.experience = experience
    self.breakLength = breakLength
    self.schedule = schedule
    self.limitations = limitations
    self.baseline = baseline
  }

  public static let empty = TrainingProfile()

  /// Conservative loads, tests instead of 1RM, slower progression (see `ReturnModeRules`).
  public var isReturnMode: Bool { breakLength != nil }
}
