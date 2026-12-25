import IssueReporting
import Models
import Observation
import SwiftUINavigation

@Observable
public final class LimitationsModel: HashableObject {
  public var limitations: Limitations
  public var alert: AlertState<SaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (TrainingProfile) async -> Void = unimplemented("LimitationsModel.onContinue")

  @ObservationIgnored private let saver = ProfileStepSaver()
  private let profile: TrainingProfile

  public init(profile: TrainingProfile) {
    self.profile = profile
    self.limitations = profile.limitations
  }

  public var canContinue: Bool { !isSaving }

  public func areaTapped(_ area: BodyArea) {
    limitations.toggle(area)
  }

  public func shoulderLimitTapped(overheadOnly: Bool) {
    limitations.shoulderOverheadOnly = overheadOnly
  }

  public func noneTapped() {
    limitations.selectNone()
  }

  public func continueButtonTapped() async {
    guard canContinue else { return }
    isSaving = true
    defer { isSaving = false }
    var updated = profile
    updated.limitations = limitations
    updated.limitations.notes = limitations.notes.trimmingCharacters(in: .whitespacesAndNewlines)
    guard await saver.save(updated, step: .limitations) else {
      alert = .saveFailed
      return
    }
    await onContinue(updated)
  }

  public func alertButtonTapped(_ action: SaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await continueButtonTapped() }
  }
}
