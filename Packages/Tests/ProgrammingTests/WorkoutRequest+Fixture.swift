import ExerciseLibrary
import Foundation
import Models
import Programming
import TestSupport

extension WorkoutRequest {
  static func fixture(
    goal: TrainingGoal = .hybrid,
    experience: ExperienceLevel = .some,
    breakLength: BreakLength? = nil,
    days: Int = 3,
    minutes: Int = 60,
    limitations: Set<BodyArea> = [],
    gym: GymTemplate = .raceReady,
    checkIn: CheckIn = .good,
    history: [Workout] = [],
    now: Date = .mockNow,
    seed: UInt64 = 1
  ) -> Self {
    WorkoutRequest(
      profile: TrainingProfile(
        goal: goal,
        experience: experience,
        breakLength: breakLength,
        schedule: TrainingSchedule(daysPerWeek: days, sessionMinutes: minutes),
        limitations: Limitations(areas: limitations)
      ),
      equipment: gym.equipment,
      checkIn: checkIn,
      history: history,
      now: now,
      seed: seed
    )
  }
}

extension WorkoutOutcome {
  var plan: WorkoutPlan? {
    guard case let .workout(plan) = self else { return nil }
    return plan
  }
}

extension WorkoutPlan {
  func workout(at date: Date) -> Workout {
    Workout(id: Workout.ID(UUID()), activity: .training(self), checkIn: .good, startedAt: date)
  }
}

extension Date {
  static func day(_ offset: Double) -> Date { mockNow.addingTimeInterval(offset * 86_400) }
}

extension WorkoutEngine {
  static func bundled() throws -> Self { WorkoutEngine(content: try ExerciseLibrary.bundled()) }
}
