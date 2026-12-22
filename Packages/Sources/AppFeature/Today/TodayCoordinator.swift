import CasePaths
import Dependencies
import Models
import Observation
import OnboardingFeature
import SettingsFeature
import SwiftUINavigation

/// Owns navigation inside the Today tab: Profile, and the onboarding steps reused to edit its answers.
@Observable
public final class TodayCoordinator: HashableObject {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case profile(ProfileModel)
    case goal(GoalModel)
    case startingPoint(StartingPointModel)
    case schedule(ScheduleModel)
    case limitations(LimitationsModel)
  }

  public var path: [Path] = []

  /// Captured so child models see the same dependencies (`withDependencies(from:)`).
  @ObservationIgnored @Dependency(\.self) private var dependencies

  public init() {}

  public func profileButtonTapped() {
    // A double tap must not push Profile twice.
    guard path.isEmpty else { return }
    let profile = withDependencies(from: self) { ProfileModel() }
    profile.onEdit = { [weak self, weak profile] field, training in
      guard let self, let profile else { return }
      edit(field, of: training, from: profile)
    }
    path.append(.profile(profile))
  }

  private func edit(_ field: ProfileModel.Field, of training: TrainingProfile, from profile: ProfileModel) {
    // A double tap must not push the editor twice.
    guard path.last == .profile(profile) else { return }
    withDependencies(from: self) {
      switch field {
      case .goal:
        let model = GoalModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(Path.goal) }
        path.append(.goal(model))
      case .schedule:
        let model = ScheduleModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(Path.schedule) }
        path.append(.schedule(model))
      case .returnMode:
        let model = StartingPointModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(Path.startingPoint) }
        path.append(.startingPoint(model))
      case .limitations:
        let model = LimitationsModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(Path.limitations) }
        path.append(.limitations(model))
      }
    }
  }

  /// Shows the saved answer in Profile and closes the editor, unless the user already left it.
  private func onSaved(
    from profile: ProfileModel,
    editor: @escaping () -> Path?
  ) -> (TrainingProfile) async -> Void {
    { [weak self, weak profile] training in
      profile?.trainingProfileSaved(training)
      guard let self, let editor = editor(), path.last == editor else { return }
      path.removeLast()
    }
  }
}
