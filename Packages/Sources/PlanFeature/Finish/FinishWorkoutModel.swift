import Dependencies
import Foundation
import IssueReporting
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation

/// "Finish workout?": shows the time and stores the end once confirmed.
@Observable
public final class FinishWorkoutModel: HashableObject, Identifiable {
  public let workout: Workout
  /// When Finish was tapped. Thinking about the answer does not make the workout longer.
  public let endedAt: Date
  public private(set) var isSaving = false
  public private(set) var saveFailed = false

  public var onFinished: (Workout) -> Void = unimplemented("FinishWorkoutModel.onFinished")
  public var onClose: () -> Void = unimplemented("FinishWorkoutModel.onClose")
  /// The session had already closed on its own.
  public var onOutdated: () async -> Void = unimplemented("FinishWorkoutModel.onOutdated")

  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.planClient) private var planClient

  public init(workout: Workout) {
    @Dependency(\.date.now) var now
    self.workout = workout
    endedAt = now
  }

  public var duration: Duration { .seconds(endedAt.timeIntervalSince(workout.startedAt)) }

  public func finishButtonTapped() async {
    guard !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      onFinished(try await planClient.finishWorkout(workout.id, endedAt))
    } catch PlanClientError.closed {
      await onOutdated()
    } catch {
      logger.error("Finishing the workout failed: \(error)", category: .persistence)
      saveFailed = true
    }
  }

  public func keepTrainingButtonTapped() {
    onClose()
  }
}
