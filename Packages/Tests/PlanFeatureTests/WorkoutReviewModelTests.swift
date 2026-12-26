import Clocks
import Dependencies
import Foundation
import LoggerClient
import Models
import PlanClient
import PlanFeature
import TestSupport
import Testing

@MainActor
struct WorkoutReviewModelTests {
  let saved = LockIsolated<[WorkoutReview]>([])

  private func model(
    review: WorkoutReview? = nil,
    clock: any Clock<Duration> = ImmediateClock(),
    save: (@Sendable (WorkoutReview) throws -> Void)? = nil
  ) -> WorkoutReviewModel {
    withDependencies {
      $0.continuousClock = clock
      $0.logger.log = { _ in }
      $0.planClient.saveReview = { [saved] _, review in
        try save?(review)
        saved.withValue { $0.append(review) }
      }
    } operation: {
      WorkoutReviewModel(workout: .mock(review: review))
    }
  }

  @Test func likeIsSavedAtOnce() async {
    let model = model()
    await model.likedTapped(true)
    await model.likedTapped(false)
    #expect(saved.value == [WorkoutReview(liked: true), WorkoutReview(liked: false)])
    #expect(!model.saveFailed)
  }

  @Test func noteIsSavedAfterAPause() async {
    let clock = TestClock()
    let model = model(clock: clock)
    model.note = "Too easy"
    let typing = Task { await model.noteChanged() }
    await clock.advance(by: .milliseconds(499))
    #expect(saved.value.isEmpty)
    await clock.advance(by: .milliseconds(1))
    await typing.value
    #expect(saved.value == [WorkoutReview(note: "Too easy")])
  }

  @Test func openingASavedReviewWritesNothing() async {
    let model = model(review: WorkoutReview(liked: true, note: "Nice"))
    #expect(model.liked == true)
    #expect(model.note == "Nice")
    await model.noteChanged()
    await model.save()
    #expect(saved.value.isEmpty)
    #expect(!model.saveFailed)
  }

  @Test func failedSaveKeepsTheTextAndRetries() async {
    struct DiskFull: Error {}
    let fails = LockIsolated(true)
    let model = model { _ in if fails.value { throw DiskFull() } }
    model.note = "Good"
    await model.save()
    #expect(model.saveFailed)
    #expect(model.note == "Good")
    fails.setValue(false)
    await model.save()
    #expect(saved.value == [WorkoutReview(note: "Good")])
    #expect(!model.saveFailed)
  }

  @Test func doneAppearsWithAnAnswerOrANote() async {
    let model = model()
    #expect(!model.showsDone)
    model.note = "  "
    #expect(!model.showsDone)
    model.note = "Good"
    #expect(model.showsDone)
    model.note = ""
    await model.likedTapped(false)
    #expect(model.showsDone)
    #expect(!model.isFolded)
  }

  @Test func doneSavesTheLastWordsAndFolds() async {
    let model = model()
    model.note = "Too easy"
    await model.doneButtonTapped()
    #expect(saved.value == [WorkoutReview(note: "Too easy")])
    #expect(model.isFolded)

    model.editButtonTapped()
    #expect(!model.isFolded)
    model.note = "Too easy, add 5 kg"
    await model.doneButtonTapped()
    #expect(saved.value.last == WorkoutReview(note: "Too easy, add 5 kg"))
    #expect(model.isFolded)
  }

  @Test func doneKeepsTheCardOpenWhenSavingFails() async {
    struct DiskFull: Error {}
    let model = model { _ in throw DiskFull() }
    model.note = "Good"
    await model.doneButtonTapped()
    #expect(model.saveFailed)
    #expect(!model.isFolded)
    #expect(model.note == "Good")
  }

  @Test func onlyAFilledReviewStartsFolded() {
    #expect(model(review: WorkoutReview(liked: false)).isFolded)
    #expect(model(review: WorkoutReview(note: "Nice")).isFolded)
    #expect(!model(review: WorkoutReview(note: " ")).isFolded)
    #expect(!model().isFolded)
  }
}
