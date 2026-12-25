import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Rename a saved gym, change its equipment or delete it. Nothing is written until "Save changes".
@Observable
public final class EditGymModel: HashableObject, EquipmentEditing {
  public enum AlertAction: Equatable, Sendable {
    case retrySave
    case confirmDelete
    case confirmDiscard
  }

  public var name: String
  public var equipment: Set<Equipment>
  public var filter: EquipmentGroup?
  public var alert: AlertState<AlertAction>?
  public private(set) var isSaving = false

  public var onSaved: (Gym) -> Void = unimplemented("EditGymModel.onSaved")
  public var onDeleted: (Gym.ID) -> Void = unimplemented("EditGymModel.onDeleted")
  public var onCancel: () -> Void = unimplemented("EditGymModel.onCancel")

  /// As it is on the device.
  private let gym: Gym
  private let isActive: Bool

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored private let activeGymSaver = ActiveGymSaver()

  public init(gym: Gym, isActive: Bool) {
    self.gym = gym
    self.isActive = isActive
    self.name = gym.name
    self.equipment = gym.equipment
  }

  private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  public var isNameMissing: Bool { trimmedName.isEmpty }

  /// Items ticked or unticked, plus one for a new name.
  public var changeCount: Int {
    equipment.symmetricDifference(gym.equipment).count + (trimmedName == gym.name ? 0 : 1)
  }

  public var canSave: Bool { changeCount > 0 && !isNameMissing && !isSaving }

  public func saveButtonTapped() async {
    guard canSave else { return }
    isSaving = true
    defer { isSaving = false }
    var edited = gym
    edited.name = trimmedName
    edited.equipment = equipment
    do {
      onSaved(try await gymClient.saveGym(edited))
    } catch {
      logger.error("Saving gym failed: \(error)", category: .persistence)
      alert = .editSaveFailed
    }
  }

  /// "Cancel" and the back button.
  public func cancelButtonTapped() {
    guard !isSaving else { return }
    if changeCount > 0 {
      alert = .discardChanges
    } else {
      onCancel()
    }
  }

  public func deleteButtonTapped() {
    guard !isSaving else { return }
    alert = .deleteGym(name: gym.name, isActive: isActive)
  }

  public func alertButtonTapped(_ action: AlertAction?) async {
    alert = nil
    switch action {
    case .retrySave: await saveButtonTapped()
    case .confirmDelete: await delete()
    case .confirmDiscard: onCancel()
    case nil: break
    }
  }

  private func delete() async {
    guard !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      try await gymClient.deleteGym(gym.id)
    } catch {
      logger.error("Deleting gym failed: \(error)", category: .persistence)
      alert = .deleteFailed
      return
    }
    do {
      try await activeGymSaver.clearIfActive(gym.id)
    } catch {
      // The gym is gone and everything that reads the active gym ignores a deleted one.
      logger.error("Clearing the active gym failed: \(error)", category: .persistence)
    }
    onDeleted(gym.id)
  }
}
