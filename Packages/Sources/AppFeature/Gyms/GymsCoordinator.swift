import CasePaths
import Dependencies
import GymsFeature
import Models
import Observation
import SwiftUINavigation

/// Owns navigation inside the Gyms tab: adding a gym in two steps and editing one.
@Observable
public final class GymsCoordinator: HashableObject {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case addGym(AddGymModel)
    case equipment(EquipmentChecklistModel)
    case saved(GymSavedModel)
    case editGym(EditGymModel)
  }

  public let root: GymsModel
  public var path: [Path] = []

  /// Step 2 of the gym being added, kept so going back to fix the name does not lose the ticks.
  @ObservationIgnored private var lastChecklist: EquipmentChecklistModel?
  /// Captured so child models see the same dependencies (`withDependencies(from:)`).
  @ObservationIgnored @Dependency(\.self) private var dependencies

  public init() {
    root = GymsModel()
    root.onAddGym = { [weak self] in self?.showAddGym() }
    root.onEditGym = { [weak self] in self?.showEditGym($0, isActive: $1) }
  }

  /// "Cancel" on either step of adding a gym. Nothing was saved yet.
  public func cancelNewGymButtonTapped() {
    path = []
  }

  private func showAddGym() {
    // A double tap must not push the screen twice.
    guard path.isEmpty else { return }
    lastChecklist = nil
    let model = withDependencies(from: self) { AddGymModel(gym: nil, savesOnContinue: false) }
    model.onContinue = { [weak self, weak model] draft in
      guard let self, let model, path.last == .addGym(model) else { return }
      showEquipment(of: draft)
    }
    path.append(.addGym(model))
  }

  private func showEquipment(of draft: Gym) {
    var draft = draft
    if let last = lastChecklist?.gym, last.id == draft.id, last.template == draft.template {
      draft.equipment = last.equipment
    }
    let model = withDependencies(from: self) { EquipmentChecklistModel(gym: draft) }
    model.onSaved = { [weak self, weak model] gym in
      guard let self, let model else { return }
      let isActive = await root.gymAdded(gym)
      guard path.last == .equipment(model) else { return }
      showSaved(gym, isActive: isActive)
    }
    lastChecklist = model
    path.append(.equipment(model))
  }

  private func showSaved(_ gym: Gym, isActive: Bool) {
    let model = withDependencies(from: self) { GymSavedModel(gym: gym, isActive: isActive) }
    model.onMadeActive = { [weak self] in self?.root.gymMadeActive(gym.id) }
    model.onDone = { [weak self] in self?.path = [] }
    lastChecklist = nil
    // Replaces the steps: the gym exists, so there is nothing to go back to.
    path = [.saved(model)]
  }

  private func showEditGym(_ gym: Gym, isActive: Bool) {
    guard path.isEmpty else { return }
    let model = withDependencies(from: self) { EditGymModel(gym: gym, isActive: isActive) }
    model.onSaved = { [weak self] gym in
      self?.root.gymSaved(gym)
      self?.path = []
    }
    model.onDeleted = { [weak self] id in
      self?.root.gymDeleted(id)
      self?.path = []
    }
    model.onCancel = { [weak self] in self?.path = [] }
    path.append(.editGym(model))
  }
}
