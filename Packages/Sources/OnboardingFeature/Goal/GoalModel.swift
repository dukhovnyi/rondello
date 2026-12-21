import IssueReporting
import Models
import Observation
import SwiftUINavigation

@Observable
public final class GoalModel: HashableObject {
  public var selected: TrainingGoal?
  public var alert: AlertState<SaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (TrainingProfile) async -> Void = unimplemented("GoalModel.onContinue")

  @ObservationIgnored private let saver = ProfileStepSaver()
  private let profile: TrainingProfile

  public init(profile: TrainingProfile) {
    self.profile = profile
    self.selected = profile.goal
  }

  public var canContinue: Bool { selected != nil && !isSaving }

  public func goalTapped(_ goal: TrainingGoal) {
    selected = goal
  }

  public func continueButtonTapped() async {
    guard let selected, !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    var updated = profile
    updated.goal = selected
    guard await saver.save(updated, step: .goal) else {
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
