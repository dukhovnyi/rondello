import Foundation
import Tagged

/// A session the user started: a built workout or a recovery walk.
public struct Workout: Identifiable, Hashable, Codable, Sendable {
  public typealias ID = Tagged<Workout, UUID>

  public enum Activity: Hashable, Codable, Sendable {
    case training(WorkoutPlan)
    case recoveryWalk(minutes: Int)
  }

  /// A session closes on its own at midnight, but never sooner than this after its start.
  public static let minimumOpenTime: TimeInterval = 3 * 60 * 60
  /// One full session and, after a warning, a light one.
  public static let maxPerDay = 2
  /// How long an accidental start can be undone.
  public static let cancelWindow: TimeInterval = 10 * 60

  public let id: ID
  public var activity: Activity
  /// `nil` when the gym does not matter (a walk).
  public var gymID: Gym.ID?
  public var checkIn: CheckIn
  public var startedAt: Date
  /// `nil` when the user never tapped Finish.
  public var endedAt: Date?
  public var review: WorkoutReview?
  /// Empty for a walk.
  public var progress: WorkoutProgress

  public init(
    id: ID,
    activity: Activity,
    gymID: Gym.ID? = nil,
    checkIn: CheckIn,
    startedAt: Date,
    endedAt: Date? = nil,
    review: WorkoutReview? = nil,
    progress: WorkoutProgress = WorkoutProgress()
  ) {
    self.id = id
    self.activity = activity
    self.gymID = gymID
    self.checkIn = checkIn
    self.startedAt = startedAt
    self.endedAt = endedAt
    self.review = review
    self.progress = progress
  }

  /// `nil` when the user never tapped Finish.
  public var duration: TimeInterval? {
    endedAt.map { $0.timeIntervalSince(startedAt) }
  }

  /// `nil` for a walk.
  public var plan: WorkoutPlan? {
    guard case let .training(plan) = activity else { return nil }
    return plan
  }

  /// When the session closes if the user does not finish it.
  public func closesAt(calendar: Calendar) -> Date {
    Self.closingTime(startedAt: startedAt, calendar: calendar)
  }

  public static func closingTime(startedAt: Date, calendar: Calendar) -> Date {
    let earliest = startedAt.addingTimeInterval(minimumOpenTime)
    let startOfDay = calendar.startOfDay(for: startedAt)
    guard let midnight = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return earliest }
    return max(midnight, earliest)
  }

  public func isActive(at date: Date, calendar: Calendar) -> Bool {
    endedAt == nil && date < closesAt(calendar: calendar)
  }

  public func canCancel(at date: Date) -> Bool {
    endedAt == nil && date < startedAt.addingTimeInterval(Self.cancelWindow)
  }
}
