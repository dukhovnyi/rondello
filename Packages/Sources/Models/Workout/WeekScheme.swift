import Tagged

/// Ordered sessions for a goal and a number of days. They form a queue, not a calendar.
public struct WeekScheme: Hashable, Decodable, Sendable {
  public let goal: TrainingGoal
  public let daysPerWeek: Int
  public let sessions: [[BlockTemplate.ID]]
}
