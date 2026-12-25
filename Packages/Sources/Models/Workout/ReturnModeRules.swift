import Tagged

/// Return after a break. Numbers are owned by the product owner (`docs/README.md`).
public struct ReturnModeRules: Hashable, Decodable, Sendable {
  public struct Week: Hashable, Decodable, Sendable {
    /// Share of the template's volume.
    public let volume: Double
    public let rpeCap: Int
    /// Rest of interval blocks as a multiple of work.
    public let restPerWork: Double
    public let maxSessionsPerWeek: Int?
    public let bannedFormats: Set<BlockFormat>
    public let bannedPatterns: Set<MovementPattern>
    /// Own sessions of the first weeks. Empty means the goal's usual ones.
    public let sessions: [[BlockTemplate.ID]]
  }

  /// A gap this long starts return mode even when the profile does not ask for it.
  public let breakDays: Double
  /// From here all the weeks apply; a shorter gap needs only `shortBreakWeeks`.
  public let longBreakDays: Double
  public let shortBreakWeeks: Int
  public let warmUp: Int
  public let maxLevel: Int
  public let excludedExercises: Set<Exercise.ID>
  /// Running in one session.
  public let maxRunSeconds: Double
  public let weeks: [Week]
}
