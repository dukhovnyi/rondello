import Dependencies
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation

/// "How was it?" after a workout. Every change is saved on its own; there is no Save button to forget.
@Observable
public final class WorkoutReviewModel: HashableObject, Identifiable {
  public enum Status: Equatable, Sendable {
    case unchanged, saved, failed
  }

  public let workoutID: Workout.ID
  public private(set) var liked: Bool?
  public var note: String
  public private(set) var status: Status = .unchanged
  private var saved: WorkoutReview

  @ObservationIgnored @Dependency(\.continuousClock) private var clock
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.planClient) private var planClient

  static let autosaveDelay = Duration.milliseconds(500)

  public init(workout: Workout) {
    workoutID = workout.id
    let review = workout.review ?? WorkoutReview()
    saved = review
    liked = review.liked
    note = review.note
  }

  public func likedTapped(_ liked: Bool) async {
    self.liked = liked
    await save()
  }

  /// Runs after every keystroke; a newer one cancels it.
  public func noteChanged() async {
    do {
      try await clock.sleep(for: Self.autosaveDelay)
    } catch { return }
    await save()
  }

  /// Also called when the screen goes away, so the last words are not lost.
  public func save() async {
    let review = WorkoutReview(liked: liked, note: note)
    guard review != saved else { return }
    do {
      try await planClient.saveReview(workoutID, review)
      saved = review
      status = .saved
    } catch is CancellationError {
      return
    } catch {
      logger.error("Saving the review failed: \(error)", category: .persistence)
      status = .failed
    }
  }
}
