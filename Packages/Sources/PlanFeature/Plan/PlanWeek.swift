import Foundation

/// One page of the calendar and one section of the list.
public struct PlanWeek: Identifiable, Hashable, Sendable {
  /// Starts of its seven days.
  public let days: [Date]
  /// 0 is this week, 1 the next one.
  public let offset: Int
  /// Oldest first.
  public let entries: [PlanEntry]

  public var id: Date { days[0] }
}
