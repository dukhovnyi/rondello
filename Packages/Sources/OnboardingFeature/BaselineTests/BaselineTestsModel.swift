import IssueReporting
import Models
import Observation
import SwiftUINavigation

@Observable
public final class BaselineTestsModel: HashableObject {
  public var gobletSquatText: String
  public var rowText: String
  public var pushUpsText: String
  public var alert: AlertState<SaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onFinished: (TrainingProfile) async -> Void = unimplemented("BaselineTestsModel.onFinished")

  @ObservationIgnored private let saver = ProfileStepSaver()
  private let profile: TrainingProfile
  /// What the last tap asked to save, so "Try again" repeats the same choice.
  private var pendingBaseline: BaselineTests?

  public init(profile: TrainingProfile) {
    self.profile = profile
    self.gobletSquatText = profile.baseline.gobletSquatKg.map(BaselineInput.format(kg:)) ?? ""
    self.rowText = profile.baseline.row500mSeconds.map(BaselineInput.format(rowSeconds:)) ?? ""
    self.pushUpsText = profile.baseline.pushUps.map(String.init) ?? ""
  }

  public var isReturnMode: Bool { profile.isReturnMode }

  public var isGobletSquatInvalid: Bool { BaselineInput.gobletSquatKg(gobletSquatText) == nil }
  public var isRowInvalid: Bool { BaselineInput.row500mSeconds(rowText) == nil }
  public var isPushUpsInvalid: Bool { BaselineInput.pushUps(pushUpsText) == nil }

  public var canBuild: Bool {
    !isGobletSquatInvalid && !isRowInvalid && !isPushUpsInvalid && !isSaving
  }

  public func buildButtonTapped() async {
    guard canBuild,
          case let .some(squat) = BaselineInput.gobletSquatKg(gobletSquatText),
          case let .some(row) = BaselineInput.row500mSeconds(rowText),
          case let .some(pushUps) = BaselineInput.pushUps(pushUpsText)
    else { return }
    await finish(with: BaselineTests(gobletSquatKg: squat, row500mSeconds: row, pushUps: pushUps))
  }

  /// Skips the numbers: the first session starts with the tests.
  public func testInFirstSessionButtonTapped() async {
    guard !isSaving else { return }
    await finish(with: .notTested)
  }

  public func alertButtonTapped(_ action: SaveFailedAlertAction?) async {
    alert = nil
    guard action == .retry, let pendingBaseline else { return }
    await finish(with: pendingBaseline)
  }

  private func finish(with baseline: BaselineTests) async {
    isSaving = true
    defer { isSaving = false }
    pendingBaseline = baseline
    var updated = profile
    updated.baseline = baseline
    guard await saver.save(updated, step: .baselineTests) else {
      alert = .saveFailed
      return
    }
    pendingBaseline = nil
    await onFinished(updated)
  }
}
