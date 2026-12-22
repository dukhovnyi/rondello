import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Pick the template a gym's equipment starts from and, optionally, name it.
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

  /// Used when the name is left empty, so choosing a template is the only required tap.
  public static let defaultName = "My gym"

  public var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  /// The name that gets saved: what the user typed, or ``defaultName``.
  public var resolvedName: String { trimmedName.isEmpty ? Self.defaultName : trimmedName }

  public var canContinue: Bool { !isSaving }

  public func templateTapped(_ template: GymTemplate) {
    self.template = template
  }

  public func continueButtonTapped() async {
    guard canContinue else { return }
    isSaving = true
    defer { isSaving = false }

    var draft = gym ?? Gym(id: Gym.ID(uuid()), name: resolvedName, template: template, createdAt: now, updatedAt: now)
    draft.name = resolvedName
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
