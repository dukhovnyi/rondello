import CasePaths
import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation
import UserClient

/// The Gyms tab: the active gym (the plan is built for it) and the other saved gyms.
@Observable
public final class GymsModel: HashableObject {
  public enum LoadState: Equatable, Sendable {
    case loading, loaded, failed
  }

  @CasePathable @dynamicMemberLookup
  public enum Destination {
    case details(GymDetailsModel)
    case alert(AlertState<AlertAction>)
  }

  public enum AlertAction: Equatable, Sendable {
    case retryTrainHere(Gym.ID)
  }

  public private(set) var loadState = LoadState.loading
  /// Oldest first.
  public private(set) var gyms: [Gym] = []
  private var activeID: Gym.ID?
  private var isSaving = false
  public var destination: Destination?

  public var onAddGym: () -> Void = unimplemented("GymsModel.onAddGym")
  public var onEditGym: (_ gym: Gym, _ isActive: Bool) -> Void = unimplemented("GymsModel.onEditGym")

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored private let activeGymSaver = ActiveGymSaver()

  public init() {}

  /// `nil` when none was chosen or the chosen one was deleted.
  public var activeGym: Gym? { gyms.first { $0.id == activeID } }
  public var otherGyms: [Gym] { gyms.filter { $0.id != activeID } }

  /// Runs whenever the tab appears: Today can add gyms and set the first active one.
  public func task() async {
    do {
      let gyms = try await gymClient.fetchGyms()
      let activeID = try await userClient.fetchUser()?.homeGymID
      self.gyms = gyms
      self.activeID = activeID
      loadState = .loaded
    } catch is CancellationError {
      return
    } catch {
      logger.error("Loading gyms failed: \(error)", category: .persistence)
      // Gyms that are already on screen stay there.
      if loadState != .loaded { loadState = .failed }
    }
  }

  public func retryButtonTapped() async {
    loadState = .loading
    await task()
  }

  // MARK: - User intents

  public func gymTapped(_ id: Gym.ID) {
    guard let gym = gym(id) else { return }
    let model = withDependencies(from: self) { GymDetailsModel(gym: gym, isActive: id == activeID) }
    model.onMadeActive = { [weak self] in
      self?.gymMadeActive(id)
      self?.destination = nil
    }
    model.onEdit = { [weak self] in
      self?.destination = nil
      self?.editGymTapped(id)
    }
    destination = .details(model)
  }

  public func editGymTapped(_ id: Gym.ID) {
    guard let gym = gym(id) else { return }
    onEditGym(gym, id == activeID)
  }

  /// "Train here from now on" in a row's context menu.
  public func trainHereTapped(_ id: Gym.ID) async {
    guard !isSaving, id != activeID else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      try await activeGymSaver.makeActive(id)
      gymMadeActive(id)
    } catch {
      logger.error("Changing the active gym failed: \(error)", category: .persistence)
      destination = .alert(.trainHereFailed(id))
    }
  }

  public func alertButtonTapped(_ action: AlertAction?) async {
    destination = nil
    if case let .retryTrainHere(id) = action { await trainHereTapped(id) }
  }

  public func addGymButtonTapped() {
    onAddGym()
  }

  // MARK: - Results of other screens

  /// Shows a new gym. The very first one becomes active: there is nothing to choose between.
  /// Returns whether the gym is active.
  public func gymAdded(_ gym: Gym) async -> Bool {
    let isFirst = loadState == .loaded && gyms.isEmpty
    gymSaved(gym)
    guard isFirst else { return gym.id == activeID }
    do {
      try await activeGymSaver.makeActive(gym.id)
      gymMadeActive(gym.id)
      return true
    } catch {
      // The gym itself is saved; the user can still make it active by hand.
      logger.error("Making the first gym active failed: \(error)", category: .persistence)
      return false
    }
  }

  public func gymSaved(_ gym: Gym) {
    if let index = gyms.firstIndex(where: { $0.id == gym.id }) {
      gyms[index] = gym
    } else {
      gyms.append(gym)
    }
  }

  public func gymMadeActive(_ id: Gym.ID) {
    activeID = id
  }

  public func gymDeleted(_ id: Gym.ID) {
    gyms.removeAll { $0.id == id }
    if activeID == id { activeID = nil }
  }

  private func gym(_ id: Gym.ID) -> Gym? {
    gyms.first { $0.id == id }
  }
}

extension AlertState where Action == GymsModel.AlertAction {
  static func trainHereFailed(_ id: Gym.ID) -> Self {
    AlertState {
      TextState("Couldn't change your gym")
    } actions: {
      ButtonState(action: .retryTrainHere(id)) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Please try again.")
    }
  }
}
