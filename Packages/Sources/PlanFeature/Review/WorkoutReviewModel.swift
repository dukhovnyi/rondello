import Dependencies
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation

/// "How was it?" after a workout. Every change is saved on its own; Done only folds the card into a summary.
@Observable
public final class WorkoutReviewModel: HashableObject, Identifiable {
  public let workoutID: Workout.ID
  public private(set) var liked: Bool?
  public var note: String
  public private(set) var saveFailed = false
  /// Shows what the user thought instead of asking. A review from before starts folded.
  public private(set) var isFolded: Bool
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
    isFolded = !review.isEmpty
  }

  private var current: WorkoutReview { WorkoutReview(liked: liked, note: note) }

  /// Nothing to be done with until there is an answer or a note.
  public var showsDone: Bool { !current.isEmpty }

  /// Folds only what is saved: after a failure the card stays open with the text.
  public func doneButtonTapped() async {
    await save()
    guard showsDone, current == saved else { return }
    isFolded = true
  }

  public func editButtonTapped() { isFolded = false }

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
    let review = current
    guard review != saved else {
      saveFailed = false
      return
    }
    do {
      try await planClient.saveReview(workoutID, review)
      saved = review
      saveFailed = false
    } catch is CancellationError {
      return
    } catch {
      logger.error("Saving the review failed: \(error)", category: .persistence)
      saveFailed = true
    }
  }
}
