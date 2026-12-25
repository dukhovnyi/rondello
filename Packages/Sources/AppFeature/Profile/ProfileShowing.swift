import Dependencies
import Models
import OnboardingFeature
import SettingsFeature

/// A tab coordinator that opens Profile on its own navigation stack.
protocol ProfileShowing: AnyObject {
  associatedtype Path: Hashable
  var path: [Path] { get set }
  /// Where Profile and its editors go in the tab's own path.
  func step(_ profile: ProfilePath) -> Path
}

extension ProfileShowing {
  func showProfile() {
    // A double tap must not push Profile twice.
    guard path.isEmpty else { return }
    let profile = withDependencies(from: self) { ProfileModel() }
    profile.onEdit = { [weak self, weak profile] field, training in
      guard let self, let profile else { return }
      edit(field, of: training, from: profile)
    }
    path.append(step(.root(profile)))
  }

  private func edit(_ field: ProfileModel.Field, of training: TrainingProfile, from profile: ProfileModel) {
    // A double tap must not push the editor twice.
    guard path.last == step(.root(profile)) else { return }
    withDependencies(from: self) {
      switch field {
      case .goal:
        let model = GoalModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(ProfilePath.goal) }
        path.append(step(.goal(model)))
      case .schedule:
        let model = ScheduleModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(ProfilePath.schedule) }
        path.append(step(.schedule(model)))
      case .returnMode:
        let model = StartingPointModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(ProfilePath.startingPoint) }
        path.append(step(.startingPoint(model)))
      case .limitations:
        let model = LimitationsModel(profile: training)
        model.onContinue = onSaved(from: profile) { [weak model] in model.map(ProfilePath.limitations) }
        path.append(step(.limitations(model)))
      }
    }
  }

  /// Shows the saved answer in Profile and closes the editor, unless the user already left it.
  private func onSaved(
    from profile: ProfileModel,
    editor: @escaping () -> ProfilePath?
  ) -> (TrainingProfile) async -> Void {
    { [weak self, weak profile] training in
      profile?.trainingProfileSaved(training)
      guard let self, let editor = editor(), path.last == step(editor) else { return }
      path.removeLast()
    }
  }

  /// Edits the schedule without going through Profile.
  func showSchedule(of training: TrainingProfile) {
    guard path.isEmpty else { return }
    let model = withDependencies(from: self) { ScheduleModel(profile: training) }
    model.onContinue = { [weak self, weak model] _ in
      guard let self, let model, path.last == step(.schedule(model)) else { return }
      path.removeLast()
    }
    path.append(step(.schedule(model)))
  }
}
