import CasePaths
import Dependencies
import GymsFeature
import Models
import Observation
import OnboardingFeature
import PlanFeature
import SwiftUINavigation

/// Owns navigation inside the Today tab: the gym sheet, Profile, and the onboarding steps
/// reused to finish what was set up later.
@Observable
public final class TodayCoordinator: HashableObject, @MainActor ProfileShowing {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case profile(ProfilePath)
    case addGym(AddGymModel)
    case equipment(EquipmentChecklistModel)
    case baselineTests(BaselineTestsModel)
    case workout(Workout)
  }

  public let root: TodayModel
  public var path: [Path] = []
  /// The "Choose a gym" sheet.
  public var chooseGym: ChooseGymModel?

  /// Captured so child models see the same dependencies (`withDependencies(from:)`).
  @ObservationIgnored @Dependency(\.self) private var dependencies

  func step(_ profile: ProfilePath) -> Path { .profile(profile) }

  public init() {
    root = TodayModel()
    root.onProfile = { [weak self] in self?.showProfile() }
    root.onChooseGym = { [weak self] in self?.showChooseGym(selected: $0, planned: $1) }
    root.onWorkout = { [weak self] in self?.showWorkout($0) }
    root.onAddGym = { [weak self] in self?.showAddGym() }
    root.onBaselineTests = { [weak self] in self?.showBaselineTests(for: $0) }
  }

  private func showWorkout(_ workout: Workout) {
    guard path.isEmpty else { return }
    path.append(.workout(workout))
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
}
