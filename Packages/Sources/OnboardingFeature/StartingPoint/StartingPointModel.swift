import IssueReporting
import Models
import Observation
import SwiftUINavigation

@Observable
public final class StartingPointModel: HashableObject {
  public var experience: ExperienceLevel?
  public var isReturning: Bool
  public var breakLength: BreakLength?
  public var alert: AlertState<SaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (TrainingProfile) async -> Void = unimplemented("StartingPointModel.onContinue")

  @ObservationIgnored private let saver = ProfileStepSaver()
  private let profile: TrainingProfile

  public init(profile: TrainingProfile) {
    self.profile = profile
    self.experience = profile.experience
    self.isReturning = profile.breakLength != nil
    self.breakLength = profile.breakLength
  }

  /// Return mode needs to know how long the break was.
  public var canContinue: Bool {
    experience != nil && (!isReturning || breakLength != nil) && !isSaving
  }

  public func experienceTapped(_ level: ExperienceLevel) {
    experience = level
  }

  public func returningToggled(_ isOn: Bool) {
    isReturning = isOn
    if !isOn { breakLength = nil }
  }

  public func breakLengthTapped(_ length: BreakLength) {
    breakLength = length
  }

  public func continueButtonTapped() async {
    guard canContinue else { return }
    isSaving = true
    defer { isSaving = false }
    var updated = profile
    updated.experience = experience
    updated.breakLength = isReturning ? breakLength : nil
    guard await saver.save(updated, step: .startingPoint) else {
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
