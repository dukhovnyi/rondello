import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation

/// Pick the kind of gym, which decides the equipment ticked at first, and, optionally, name it.
/// Creates the gym the first time; later visits edit the same gym.
/// With `savesOnContinue` off, `onContinue` gets a draft that is not on the device yet.
@Observable
public final class AddGymModel: HashableObject {
  public var name: String
  public var template: GymTemplate
  public var alert: AlertState<GymSaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (Gym) async -> Void = unimplemented("AddGymModel.onContinue")
  /// Leaves without a gym. Set only where a gym is optional (onboarding); `nil` hides the button.
  public var onSetUpLater: (() async -> Void)?

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.uuid) private var uuid
  @ObservationIgnored @Dependency(\.date.now) private var now

  private var gym: Gym?
  private let savesOnContinue: Bool

  /// - Parameters:
  ///   - gym: The gym to edit, or `nil` to create one.
  ///   - savesOnContinue: `false` where the flow can be cancelled and the next step saves the gym.
  public init(gym: Gym?, savesOnContinue: Bool = true) {
    self.gym = gym
    self.savesOnContinue = savesOnContinue
    self.name = gym?.name ?? ""
    self.template = gym?.template ?? .raceReady
  }

  /// Used when the name is left empty, so the kind of gym is the only required choice.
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
      let saved = savesOnContinue ? try await gymClient.saveGym(draft) : draft
      gym = saved
      await onContinue(saved)
    } catch {
      logger.error("Saving gym failed: \(error)", category: .persistence)
      alert = .gymSaveFailed
    }
  }

  /// Saves nothing: the typed name and template are dropped on purpose.
  public func setUpLaterButtonTapped() async {
    guard !isSaving, let onSetUpLater else { return }
    isSaving = true
    defer { isSaving = false }
    await onSetUpLater()
  }

  public func alertButtonTapped(_ action: GymSaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await continueButtonTapped() }
  }
}
