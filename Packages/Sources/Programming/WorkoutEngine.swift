import Foundation
import Models

/// The one entry point: builds a workout, checks it, and falls back to an easy one if the check fails.
public struct WorkoutEngine: Sendable {
  public let content: TrainingContent

  public init(content: TrainingContent) {
    self.content = content
  }

  /// What the next session will be, shown before the start. Exercises are not picked yet.
  public func preview(
    profile: TrainingProfile,
    equipment: Set<Equipment>,
    history: [Workout],
    now: Date
  ) -> SessionPreview {
    // The seed only decides exercises, so any value gives the same preview.
    let request = WorkoutRequest(
      profile: profile, equipment: equipment, checkIn: .good, history: history, now: now, seed: 0
    )
    return SessionPlanner(content: content).draft(for: request).preview
  }

  /// What the sessions on these dates will be if the user trains on every one of them.
  /// `nil` where the user would be advised to rest.
  /// - Parameter dates: Oldest first, none before the last session of `history`.
  public func forecast(
    profile: TrainingProfile,
    equipment: Set<Equipment>,
    history: [Workout],
    dates: [Date]
  ) -> [SessionPreview?] {
    let planner = SessionPlanner(content: content)
    var history = history
    return dates.map { date in
      let draft = planner.draft(
        for: WorkoutRequest(
          profile: profile, equipment: equipment, checkIn: .good, history: history, now: date, seed: 0
        )
      )
      if draft.returning?.reachedWeeklyLimit == true { return nil }
      // The queue, the choice of templates and return mode look only at what was done before.
      history.append(draft.workoutWithoutExercises(at: date, contentVersion: content.contentVersion))
      return draft.preview
    }
  }

  /// - Parameter onInvalid: Called with the problems when a built workout failed the check. That is a bug
  ///   to report; the user gets the easy bodyweight workout instead.
  public func build(
    _ request: WorkoutRequest,
    onInvalid: ([WorkoutViolation]) -> Void = { _ in }
  ) -> WorkoutOutcome {
    let outcome = WorkoutBuilder(content: content).build(request)
    guard case let .workout(plan) = outcome else { return outcome }
    let violations = WorkoutValidator(content: content).violations(in: plan, for: request)
    guard !violations.isEmpty else { return outcome }
    onInvalid(violations)
    return fallback(request)
  }

  /// Short, easy and without equipment.
  func fallback(_ request: WorkoutRequest) -> WorkoutOutcome {
    var easy = request
    easy.equipment = []
    easy.checkIn.feeling = .notGreat
    return WorkoutBuilder(content: content).build(easy)
  }
}
