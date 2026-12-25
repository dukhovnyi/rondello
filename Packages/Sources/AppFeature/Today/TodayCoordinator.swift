import CasePaths
import Dependencies
import GymsFeature
import Models
import Observation
import OnboardingFeature
import PlanFeature
import SettingsFeature
import SwiftUINavigation

/// Owns navigation inside the Today tab: the gym sheet, Profile, and the onboarding steps
/// reused to edit its answers or to finish what was set up later.
@Observable
public final class TodayCoordinator: HashableObject {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case profile(ProfileModel)
    case goal(GoalModel)
    case startingPoint(StartingPointModel)
    case schedule(ScheduleModel)
    case limitations(LimitationsModel)
    case addGym(AddGymModel)
    case equipment(EquipmentChecklistModel)
    case baselineTests(BaselineTestsModel)
  }

  public let root: TodayModel
  public var path: [Path] = []
  /// The "Choose a gym" sheet.
  public var chooseGym: ChooseGymModel?

  /// Captured so child models see the same dependencies (`withDependencies(from:)`).
  @ObservationIgnored @Dependency(\.self) private var dependencies

  public init() {
    root = TodayModel()
    root.onProfile = { [weak self] in self?.showProfile() }
    root.onChooseGym = { [weak self] in self?.showChooseGym(selected: $0, planned: $1) }
    root.onAddGym = { [weak self] in self?.showAddGym() }
    root.onBaselineTests = { [weak self] in self?.showBaselineTests(for: $0) }
  }

  private func showAddGym() {
    // A double tap must not push the screen twice.
    guard path.isEmpty else { return }
    let model = withDependencies(from: self) { AddGymModel(gym: nil) }
    model.onContinue = { [weak self, weak model] gym in
      guard let self, let model else { return }
      // The gym exists from here on, even if the user leaves the checklist.
      await root.gymAdded(gym)
      guard path.last == .addGym(model) else { return }
      showEquipment(of: gym)
    }
    path.append(.addGym(model))
  }

  private func showEquipment(of gym: Gym) {
    let model = withDependencies(from: self) { EquipmentChecklistModel(gym: gym) }
    model.onSaved = { [weak self, weak model] gym in
      guard let self, let model else { return }
      await root.gymChosen(gym)
      guard path.last == .equipment(model) else { return }
      path = []
    }
    path.append(.equipment(model))
  }

  private func showBaselineTests(for training: TrainingProfile) {
    guard path.isEmpty else { return }
    let model = withDependencies(from: self) { BaselineTestsModel(profile: training) }
    model.onFinished = { [weak self, weak model] training in
      guard let self, let model else { return }
      root.trainingProfileSaved(training)
      guard path.last == .baselineTests(model) else { return }
      path.removeLast()
    }
    path.append(.baselineTests(model))
  }

  private func showChooseGym(selected: Gym.ID?, planned: Gym.ID?) {
    guard chooseGym == nil else { return }
    let model = withDependencies(from: self) { ChooseGymModel(selectedID: selected, plannedID: planned) }
    model.onChosen = { [weak self] gym in
      await self?.root.gymChosen(gym)
      self?.chooseGym = nil
    }
    model.onCancel = { [weak self] in self?.chooseGym = nil }
    chooseGym = model
  }

  private func showProfile() {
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
