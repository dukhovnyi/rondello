import Dependencies
import DependenciesMacros
import Foundation
import Models

/// Today's workout: what comes next, the start, the finish and what the user thought of it.
/// Built and stored on the device; works offline.
@DependencyClient
public struct PlanClient: Sendable {
  /// What the next workout will be about in this gym. Exercises are picked at the start.
  public var nextSession: @Sendable (_ profile: TrainingProfile, _ gym: Gym) async throws -> SessionPreview
  /// The most recent started session, finished or not.
  public var latestWorkout: @Sendable () async throws -> Workout?
  /// The session started earlier on the same day as this one.
  public var earlierSession: @Sendable (_ workout: Workout) async throws -> Workout?
  /// Every started session, newest first.
  public var workouts: @Sendable () async throws -> [Workout]
  /// What the sessions on these dates (oldest first) will be if the user trains on each of them in this gym.
  /// `nil` where the user would be advised to rest. Nothing is stored.
  public var forecast:
    @Sendable (_ profile: TrainingProfile, _ gym: Gym, _ dates: [Date]) async throws -> [SessionPreview?]
  /// Builds today's workout and stores it, or advises to rest (nothing is stored then).
  /// Throws `PlanClientError.alreadyStarted` when anything was started today.
  public var startWorkout:
    @Sendable (_ profile: TrainingProfile, _ gym: Gym, _ checkIn: CheckIn) async throws -> WorkoutStart
  /// A short, light workout after today's first session is finished; only advises to rest in return mode.
  /// Throws `PlanClientError.alreadyStarted` unless exactly one session was started today and it is over.
  public var startSecondWorkout:
    @Sendable (_ profile: TrainingProfile, _ gym: Gym, _ checkIn: CheckIn) async throws -> WorkoutStart
  /// The day's first or second session. Throws `PlanClientError.alreadyStarted` when there is no room for it.
  public var startRecoveryWalk: @Sendable (_ checkIn: CheckIn) async throws -> Workout
  /// Stores what is done and skipped, also when the session has just closed on its own.
  /// Throws `PlanClientError.closed` if the start was cancelled.
  public var saveProgress: @Sendable (_ id: Workout.ID, _ progress: WorkoutProgress) async throws -> Void
  /// Stores the end together with the workout's progress.
  /// Throws `PlanClientError.closed` when the session is not active any more.
  public var finishWorkout: @Sendable (_ workout: Workout, _ endedAt: Date) async throws -> Workout
  /// Undoes an accidental start. Throws `PlanClientError.closed` once `Workout.cancelWindow` has passed.
  public var cancelWorkout: @Sendable (_ id: Workout.ID) async throws -> Void
  public var saveReview: @Sendable (_ id: Workout.ID, _ review: WorkoutReview) async throws -> Void
  /// How to do these movements. Ones that are not in the library any more are left out.
  public var movementInfo: @Sendable (_ items: [WorkoutItem]) async throws -> [WorkoutItem: MovementInfo]
  /// Development only: forgets today's sessions, so another workout can be built.
  public var resetToday: @Sendable () async throws -> Void
}

extension PlanClient: TestDependencyKey {
  public static let testValue = PlanClient()

  public static var previewValue: PlanClient {
    let latest = LockIsolated<Workout?>(nil)
    let earlier = LockIsolated<Workout?>(nil)
    return PlanClient(
      nextSession: { _, _ in .preview },
      latestWorkout: { latest.value },
      earlierSession: { _ in earlier.value },
      workouts: { [latest.value, earlier.value].compactMap(\.self) },
      forecast: { _, _, dates in dates.map { _ in .preview } },
      startWorkout: { _, gym, checkIn in
        if let reason = checkIn.restReason { return .restAdvised(reason) }
        var workout = Workout.preview
        workout.gymID = gym.id
        workout.checkIn = checkIn
        latest.withValue { [workout] in $0 = workout }
        return .started(workout)
      },
      startSecondWorkout: { _, gym, checkIn in
        if let reason = checkIn.restReason { return .restAdvised(reason) }
        var workout = Workout.preview
        workout.gymID = gym.id
        workout.checkIn = checkIn
        earlier.setValue(latest.value)
        latest.withValue { [workout] in $0 = workout }
        return .started(workout)
      },
      startRecoveryWalk: { _ in
        var workout = Workout.preview
        workout.activity = .recoveryWalk(minutes: 20)
        earlier.setValue(latest.value)
        latest.withValue { [workout] in $0 = workout }
        return workout
      },
      saveProgress: { _, progress in latest.withValue { $0?.progress = progress } },
      finishWorkout: { _, endedAt in
        latest.withValue {
          var workout = $0 ?? .preview
          workout.endedAt = endedAt
          $0 = workout
          return workout
        }
      },
      cancelWorkout: { _ in
        latest.setValue(earlier.value)
        earlier.setValue(nil)
      },
      saveReview: { _, review in latest.withValue { $0?.review = review } },
      movementInfo: { items in
        items.reduce(into: [:]) { info, item in
          info[item] = MovementInfo(
            id: item.exerciseID?.rawValue ?? "hip_circles",
            summary: "How to do it, in short.",
            guide: MovementGuide(
              steps: ["Get into position.", "Do the movement with control.", "Return and repeat."],
              standard: "A rep counts when you finish standing tall.",
              mistakes: ["Rushing", "Holding your breath"],
              easier: "Use less weight."
            ),
            patterns: item.exerciseID == nil ? [] : [.squat],
            equipmentOptions: item.exerciseID == nil ? [] : [[.barbell20, .squatRack]]
          )
        }
      },
      resetToday: {
        latest.setValue(nil)
        earlier.setValue(nil)
      }
    )
  }
}

extension DependencyValues {
  public var planClient: PlanClient {
    get { self[PlanClient.self] }
    set { self[PlanClient.self] = newValue }
  }
}
