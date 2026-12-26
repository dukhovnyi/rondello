import Models
import Testing

struct WorkoutReviewTests {
  @Test(arguments: [("", false), (" \n", false), (" Good pace ", true)])
  func onlyWordsAreANote(note: String, hasNote: Bool) {
    #expect(WorkoutReview(note: note).hasNote == hasNote)
  }
}
