import CasePaths
import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// The "Choose a gym" sheet: pick where to train today, or add a gym on the spot.
@Observable
public final class ChooseGymModel: HashableObject, Identifiable {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case addGym(AddGymModel)
    case equipment(EquipmentChecklistModel)
  }

  public private(set) var gyms: [Gym] = []
  public private(set) var selectedID: Gym.ID?
  /// The gym the week plan is built for.
  public let plannedID: Gym.ID?
  public private(set) var loadFailed = false
  public private(set) var isSaving = false
  public var path: [Path] = []
  public var alert: AlertState<GymSaveFailedAlertAction>?

  public var onChosen: (Gym) async -> Void = unimplemented("ChooseGymModel.onChosen")
  public var onCancel: () -> Void = unimplemented("ChooseGymModel.onCancel")

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  public init(selectedID: Gym.ID?, plannedID: Gym.ID?) {
    self.selectedID = selectedID
    self.plannedID = plannedID
  }

  private var selectedGym: Gym? { gyms.first { $0.id == selectedID } }

  public var canTrainHere: Bool { selectedGym != nil && !isSaving }

  public func task() async {
    do {
      gyms = try await gymClient.fetchGyms()
      loadFailed = false
    } catch is CancellationError {
      return
    } catch {
      logger.error("Loading gyms failed: \(error)", category: .persistence)
      loadFailed = true
    }
  }

  public func gymTapped(_ id: Gym.ID) {
    selectedID = id
  }

  public func trainHereButtonTapped() async {
    guard let gym = selectedGym, !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      try await gymClient.chooseGym(gym.id)
      await onChosen(gym)
    } catch {
      logger.error("Choosing a gym failed: \(error)", category: .persistence)
      alert = .chooseGymFailed
    }
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await trainHereButtonTapped() }
  }

  public func cancelButtonTapped() {
    onCancel()
  }

  public func addGymButtonTapped() {
    guard path.isEmpty else { return }
    let model = withDependencies(from: self) { AddGymModel(gym: nil) }
    model.onContinue = { [weak self] in self?.gymCreated($0) }
    path.append(.addGym(model))
  }

  private func gymCreated(_ gym: Gym) {
    // The gym exists from here on, even if the user leaves the checklist.
    show(gym)
    guard path.last?.is(\.addGym) == true else { return }
    let model = withDependencies(from: self) { EquipmentChecklistModel(gym: gym) }
    model.onSaved = { [weak self] gym in
      self?.show(gym)
      self?.path = []
    }
    path.append(.equipment(model))
  }

  private func show(_ gym: Gym) {
    if let index = gyms.firstIndex(where: { $0.id == gym.id }) {
      gyms[index] = gym
    } else {
      gyms.append(gym)
    }
    selectedID = gym.id
  }
}
