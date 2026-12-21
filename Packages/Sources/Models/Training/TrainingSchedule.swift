/// How much time the user can train each week.
public struct TrainingSchedule: Hashable, Codable, Sendable {
  public static let daysPerWeekOptions = Array(2...6)
  public static let sessionMinutesOptions = [30, 45, 60, 75]

  public var daysPerWeek: Int
  public var sessionMinutes: Int
  /// Empty means "any days". Otherwise it must hold exactly `daysPerWeek` days.
  public var preferredDays: Set<Weekday>

  public init(daysPerWeek: Int = 3, sessionMinutes: Int = 60, preferredDays: Set<Weekday> = []) {
    self.daysPerWeek = daysPerWeek
    self.sessionMinutes = sessionMinutes
    self.preferredDays = preferredDays
  }

  public var isValid: Bool {
    Self.daysPerWeekOptions.contains(daysPerWeek)
      && Self.sessionMinutesOptions.contains(sessionMinutes)
      && (preferredDays.isEmpty || preferredDays.count == daysPerWeek)
  }

  public var minutesPerWeek: Int { daysPerWeek * sessionMinutes }

  public mutating func toggle(_ day: Weekday) {
    if preferredDays.contains(day) {
      preferredDays.remove(day)
    } else {
      preferredDays.insert(day)
    }
  }
}
