import Dependencies
import Foundation
import Models

extension Workout {
  public static func mock(
    id: UUID = UUID(200),
    activity: Activity = .training(.mock),
    checkIn: CheckIn = .good,
    startedAt: Date = .mockNow,
    endedAt: Date? = nil,
    review: WorkoutReview? = nil
  ) -> Self {
    Workout(
      id: ID(id), activity: activity, gymID: Gym.mock().id, checkIn: checkIn, startedAt: startedAt,
      endedAt: endedAt, review: review
    )
  }
}
