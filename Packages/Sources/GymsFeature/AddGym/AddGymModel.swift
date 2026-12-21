import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Name a gym and pick the template its equipment starts from.
/// Creates the gym the first time; later visits edit the same gym.
@Observable
public final class AddGymModel: HashableObject {
  public var name: String
  public var template: GymTemplate
  public var alert: AlertState<GymSaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (Gym) async -> Void = unimplemented("AddGymModel.onContinue")

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.uuid) private var uuid
  @ObservationIgnored @Dependency(\.date.now) private var now

  private var gym: Gym?

  /// - Parameter gym: The gym to edit, or `nil` to create one.
  public init(gym: Gym?) {
    self.gym = gym
    self.name = gym?.name ?? ""
    self.template = gym?.template ?? .raceReady
  }

  public var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  public var canContinue: Bool { !trimmedName.isEmpty && !isSaving }

  public func templateTapped(_ template: GymTemplate) {
    self.template = template
  }

  public func continueButtonTapped() async {
    guard canContinue else { return }
    isSaving = true
    defer { isSaving = false }

    var draft = gym ?? Gym(id: Gym.ID(uuid()), name: trimmedName, template: template, createdAt: now, updatedAt: now)
    draft.name = trimmedName
    draft.apply(template)

    do {
      let saved = try await gymClient.saveGym(draft)
      gym = saved
      await onContinue(saved)
    } catch {
      logger.error("Saving gym failed: \(error)", category: .persistence)
      alert = .gymSaveFailed
    }
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await continueButtonTapped() }
  }
}
