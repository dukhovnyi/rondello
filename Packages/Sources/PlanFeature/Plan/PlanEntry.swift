import Foundation
import Models

/// One line of the Plan list: a session that was started, or a day marked for training.
public struct PlanEntry: Identifiable, Hashable, Sendable {
  public enum ID: Hashable, Sendable {
    case workout(Workout.ID)
    case planned(Date)
  }

  public enum Content: Hashable, Sendable {
    case started(Workout, isActive: Bool)
    /// `nil` when there is no gym yet to say what it will be.
    case planned(SessionPreview?)
    /// Coming back after a break: enough sessions that week already.
    case restAdvised
  }

  public let id: ID
  /// Start of the day.
  public let day: Date
  public let content: Content

  /// Only a started workout has exercises to show: planned ones get theirs at the start, a walk has none.
  public var canBeOpened: Bool {
    if case let .started(workout, _) = content { workout.plan != nil } else { false }
  }

  static func started(_ workout: Workout, isActive: Bool, day: Date) -> Self {
    Self(id: .workout(workout.id), day: day, content: .started(workout, isActive: isActive))
  }

  static func planned(_ content: Content, day: Date) -> Self {
    Self(id: .planned(day), day: day, content: content)
  }
}
