import Models
import Testing

struct LimitationsTests {
  @Test func startsWithNone() {
    #expect(Limitations.none.hasNone)
  }

  @Test func toggleAreaClearsNoneAndBack() {
    var limitations = Limitations.none
    limitations.toggle(.knee)
    #expect(!limitations.hasNone)
    limitations.toggle(.knee)
    #expect(limitations.hasNone)
  }

  @Test func selectNoneClearsAreasButKeepsNotes() {
    var limitations = Limitations(areas: [.knee, .hip], notes: "Old injury")
    limitations.selectNone()
    #expect(limitations.hasNone)
    #expect(limitations.notes == "Old injury")
  }

  @Test func shoulderAnswerIsForgottenWithTheShoulder() {
    var limitations = Limitations(areas: [.shoulder, .knee], shoulderOverheadOnly: true)
    limitations.toggle(.knee)
    #expect(limitations.shoulderOverheadOnly)
    limitations.toggle(.shoulder)
    limitations.toggle(.shoulder)
    #expect(!limitations.shoulderOverheadOnly)

    limitations.shoulderOverheadOnly = true
    limitations.selectNone()
    #expect(!limitations.shoulderOverheadOnly)
  }

  @Test func returnModeFollowsBreakLength() {
    #expect(!TrainingProfile.empty.isReturnMode)
    #expect(TrainingProfile(breakLength: .underSixMonths).isReturnMode)
  }
}
