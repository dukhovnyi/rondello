import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Tick what a gym actually has. Only ticked equipment is used in plans.
@Observable
public final class EquipmentChecklistModel: HashableObject {
  public private(set) var gym: Gym
  /// `nil` shows every group.
  public var filter: EquipmentGroup?
  public var alert: AlertState<GymSaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onSaved: (Gym) async -> Void = unimplemented("EquipmentChecklistModel.onSaved")

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  public init(gym: Gym) {
    self.gym = gym
  }

  public var visibleGroups: [EquipmentGroup] {
    filter.map { [$0] } ?? EquipmentGroup.allCases
  }

  public var selectedCount: Int { gym.equipment.count }

  public func isSelected(_ item: Equipment) -> Bool {
    gym.equipment.contains(item)
  }

  public func filterTapped(_ group: EquipmentGroup?) {
    filter = group
  }

  public func equipmentToggled(_ item: Equipment) {
    if gym.equipment.contains(item) {
      gym.equipment.remove(item)
    } else {
      gym.equipment.insert(item)
    }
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
