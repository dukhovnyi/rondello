import Dependencies
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Confirms a new gym and offers to train there from now on.
@Observable
public final class GymSavedModel: HashableObject {
  public let gym: Gym
  /// The first gym is active already, so there is nothing to ask.
  public let isActive: Bool
  public private(set) var isSaving = false
  public var alert: AlertState<GymSaveFailedAlertAction>?

  public var onMadeActive: () -> Void = unimplemented("GymSavedModel.onMadeActive")
  public var onDone: () -> Void = unimplemented("GymSavedModel.onDone")

  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored private let activeGymSaver = ActiveGymSaver()

  public init(gym: Gym, isActive: Bool) {
    self.gym = gym
    self.isActive = isActive
  }

  public func trainHereButtonTapped() async {
    guard !isActive, !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      try await activeGymSaver.makeActive(gym.id)
      onMadeActive()
      onDone()
    } catch {
      logger.error("Changing the active gym failed: \(error)", category: .persistence)
      alert = .chooseGymFailed
    }
  }

  /// "Later" or "Done".
  public func doneButtonTapped() {
    guard !isSaving else { return }
    onDone()
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await trainHereButtonTapped() }
  }
}
