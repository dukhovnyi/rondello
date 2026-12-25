import Models
import TestSupport
import Testing
@testable import SettingsFeature

@MainActor
struct TrainingProfileSummaryTests {
  @Test func answeredProfile() {
    let profile = TrainingProfile.mock
    #expect(profile.goalSummary == "Hybrid")
    #expect(profile.scheduleSummary == "4 × 60 min")
    #expect(profile.returnModeSummary == "On")
    #expect(profile.limitationsSummary == "Lower back, knee")
  }

  @Test func overheadOnlyShoulderIsNamed() {
    let limits = Limitations(areas: [.shoulder, .knee], shoulderOverheadOnly: true)
    #expect(TrainingProfile(limitations: limits).limitationsSummary == "Shoulder (overhead), knee")
  }

  @Test func emptyProfile() {
    let profile = TrainingProfile.empty
    #expect(profile.goalSummary == "Not set")
    #expect(profile.returnModeSummary == "Off")
    #expect(profile.limitationsSummary == "None")
  }
}
