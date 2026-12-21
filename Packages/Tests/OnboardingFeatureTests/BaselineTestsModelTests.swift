import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import Models
@testable import OnboardingFeature
import TestSupport
import Testing
import UserClient

struct BaselineInputTests {
  @Test(arguments: [
    ("16", 16.0 as Double?),
    ("12,5", 12.5),
    ("", nil),
  ])
  func gobletSquatParses(text: String, expected: Double?) {
    #expect(BaselineInput.gobletSquatKg(text) == .some(expected))
  }

  @Test(arguments: ["abc", "0", "400", "-4"])
  func gobletSquatRejects(text: String) {
    #expect(BaselineInput.gobletSquatKg(text) == nil)
  }

  @Test(arguments: [
    ("2:05", 125 as Int?),
    ("125", 125),
    ("1:00", 60),
    ("", nil),
  ])
  func rowTimeParses(text: String, expected: Int?) {
    #expect(BaselineInput.row500mSeconds(text) == .some(expected))
  }

  @Test(arguments: ["2:5", "2:60", "0:30", "11:00", "a:bc", "1:2:3"])
  func rowTimeRejects(text: String) {
    #expect(BaselineInput.row500mSeconds(text) == nil)
  }

  @Test func pushUpsParseAndReject() {
    #expect(BaselineInput.pushUps("18") == .some(18))
    #expect(BaselineInput.pushUps("0") == .some(0))
    #expect(BaselineInput.pushUps("") == .some(nil))
    #expect(BaselineInput.pushUps("1.5") == nil)
    #expect(BaselineInput.pushUps("500") == nil)
  }

  @Test func formatsForPrefill() {
    #expect(BaselineInput.format(rowSeconds: 125) == "2:05")
    #expect(BaselineInput.format(kg: 16) == "16")
    #expect(BaselineInput.format(kg: 12.5) == "12.5")
  }
}

@MainActor
struct BaselineTestsModelTests {
  @Test func prefillsSavedResults() {
    let model = BaselineTestsModel(profile: .mock)
    #expect(model.gobletSquatText == "16")
    #expect(model.rowText == "2:05")
    #expect(model.pushUpsText == "18")
    #expect(model.isReturnMode)
  }

  @Test func invalidFieldBlocksBuild() {
    let model = BaselineTestsModel(profile: .empty)
    model.rowText = "2:99"
    #expect(model.isRowInvalid)
    #expect(!model.canBuild)
  }

  @Test func buildSavesParsedResultsAndFinishes() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let finished = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      BaselineTestsModel(profile: TrainingProfile(goal: .hybrid))
    }
    model.onFinished = { finished.setValue($0) }

    model.gobletSquatText = "20"
    model.rowText = "1:58"
    model.pushUpsText = ""
    await model.buildButtonTapped()

    expectNoDifference(saved.value?.baseline, BaselineTests(gobletSquatKg: 20, row500mSeconds: 118, pushUps: nil))
    expectNoDifference(finished.value, saved.value)
  }

  @Test func testInFirstSessionClearsResults() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      BaselineTestsModel(profile: .mock)
    }
    model.onFinished = { _ in }

    await model.testInFirstSessionButtonTapped()

    #expect(saved.value?.baseline == .notTested)
  }

  @Test func retryRepeatsTheSameChoice() async {
    let saved = LockIsolated<[BaselineTests]>([])
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { profile in
        saved.withValue { $0.append(profile.baseline) }
        if saved.value.count == 1 { throw DiskFull() }
      }
      $0.logger.log = { _ in }
    } operation: {
      BaselineTestsModel(profile: .mock)
    }
    model.onFinished = { _ in }

    await model.testInFirstSessionButtonTapped()
    #expect(model.alert == .saveFailed)
    await model.alertButtonTapped(.retry)

    #expect(saved.value == [.notTested, .notTested])
    #expect(model.alert == nil)
  }
}
