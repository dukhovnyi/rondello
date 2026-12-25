import Dependencies
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// The sheet of one gym: its equipment, "Train here from now on" and "Edit gym".
@Observable
public final class GymDetailsModel: HashableObject, Identifiable {
  public let gym: Gym
  /// The active gym offers only editing.
  public let isActive: Bool
  public private(set) var isSaving = false
  public var alert: AlertState<GymSaveFailedAlertAction>?

  public var onMadeActive: () -> Void = unimplemented("GymDetailsModel.onMadeActive")
  public var onEdit: () -> Void = unimplemented("GymDetailsModel.onEdit")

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
    } catch {
      logger.error("Changing the active gym failed: \(error)", category: .persistence)
      alert = .chooseGymFailed
    }
  }

  public func editButtonTapped() {
    guard !isSaving else { return }
    onEdit()
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await trainHereButtonTapped() }
  }
}
