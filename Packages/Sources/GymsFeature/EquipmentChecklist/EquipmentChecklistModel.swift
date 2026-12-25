import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Tick what a gym actually has. Only ticked equipment is used in plans.
@Observable
public final class EquipmentChecklistModel: HashableObject, EquipmentEditing {
  public private(set) var gym: Gym
  public var filter: EquipmentGroup?
  public var alert: AlertState<GymSaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onSaved: (Gym) async -> Void = unimplemented("EquipmentChecklistModel.onSaved")

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  public init(gym: Gym) {
    self.gym = gym
  }

  public var equipment: Set<Equipment> {
    get { gym.equipment }
    set { gym.equipment = newValue }
  }

  public func saveButtonTapped() async {
    guard !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      let saved = try await gymClient.saveGym(gym)
      gym = saved
      await onSaved(saved)
    } catch {
      logger.error("Saving equipment failed: \(error)", category: .persistence)
      alert = .gymSaveFailed
    }
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await saveButtonTapped() }
  }
}
