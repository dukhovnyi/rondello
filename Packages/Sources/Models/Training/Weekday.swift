import Foundation

/// Days of the week, Monday first (ISO 8601). Raw values are persisted.
public enum Weekday: String, CaseIterable, Codable, Comparable, Sendable {
  case monday, tuesday, wednesday, thursday, friday, saturday, sunday

  public static func < (lhs: Self, rhs: Self) -> Bool {
    lhs.index < rhs.index
  }

  public init(_ date: Date, calendar: Calendar) {
    // `Calendar` counts from Sunday = 1.
    self = Self.allCases[(calendar.component(.weekday, from: date) + 5) % 7]
  }

  private var index: Int { Self.allCases.firstIndex(of: self) ?? 0 }
}
