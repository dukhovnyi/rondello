import Foundation
import Models

/// Everything a workout depends on. The builder reads nothing else.
public struct WorkoutRequest: Sendable {
  public var profile: TrainingProfile
  public var equipment: Set<Equipment>
  public var checkIn: CheckIn
  /// Past sessions, in any order.
  public var history: [Workout]
  /// The session already done today, also part of `history`. The next one can only be light.
  public var earlierToday: Workout?
  public var now: Date
  public var seed: UInt64

  public init(
    profile: TrainingProfile,
    equipment: Set<Equipment>,
    checkIn: CheckIn,
    history: [Workout] = [],
    earlierToday: Workout? = nil,
    now: Date,
    seed: UInt64
  ) {
    self.profile = profile
    self.equipment = equipment
    self.checkIn = checkIn
    self.history = history
    self.earlierToday = earlierToday
    self.now = now
    self.seed = seed
  }
}
