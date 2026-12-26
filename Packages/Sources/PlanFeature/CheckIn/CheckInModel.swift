import CasePaths
import Dependencies
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation
import UserClient

/// The sheet between "Start workout" and the workout: how the user feels, then what is off.
@Observable
public final class CheckInModel: HashableObject, Identifiable {
  /// What the answers lead to.
  public enum Session: Hashable, Sendable {
    case workout
    /// The second one of the day.
    case easyWorkout
    /// The second session of the day in return mode.
    case walk
  }

  @CasePathable
  public enum Step: Hashable, Sendable {
    /// Figma `11q`, `11q.1`: rest is better than a second session.
    case trainAgain
    /// Figma `11e`.
    case feeling
    /// Figma `11f`.
    case details
    /// Figma `11g`, `11l`: no workout today.
    case rest(RestReason)
  }

  public let session: Session
  public private(set) var step: Step
  public private(set) var checkIn: CheckIn = .good
  public private(set) var isStarting = false
  public var alert: AlertState<CheckInAlertAction>?

  public var onStarted: (Workout) -> Void = unimplemented("CheckInModel.onStarted")
  public var onClose: () -> Void = unimplemented("CheckInModel.onClose")
  /// A start is not possible any more, for example because the day was already used.
  public var onOutdated: () async -> Void = unimplemented("CheckInModel.onOutdated")

  private let gymID: Gym.ID

  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.planClient) private var planClient
  @ObservationIgnored @Dependency(\.userClient) private var userClient

  public init(gymID: Gym.ID, session: Session = .workout) {
    self.gymID = gymID
    self.session = session
    step = session == .workout ? .feeling : .trainAgain
  }

  /// The warning was read: the usual questions follow.
  public func trainAgainButtonTapped() {
    guard step == .trainAgain else { return }
    step = .feeling
  }

  /// "Good" needs no more questions.
  public func feelingTapped(_ feeling: Feeling) async {
    guard !isStarting else { return }
    checkIn.feeling = feeling
    if feeling == .good {
      checkIn = .good
      await start()
    } else {
      step = .details
    }
  }

  public func symptomTapped(_ symptom: Symptom) {
    checkIn.symptoms.formSymmetricDifference([symptom])
  }

  public func painTapped(_ area: BodyArea) {
    checkIn.pain.formSymmetricDifference([area])
  }

  public func warningSignTapped(_ sign: WarningSign) {
    checkIn.warningSigns.formSymmetricDifference([sign])
  }

  public func buildButtonTapped() async {
    if let reason = checkIn.restReason {
      step = .rest(reason)
    } else {
      await start()
    }
  }

  public func backButtonTapped() {
    guard !isStarting else { return }
    step = .feeling
  }

  /// Rest is not a start, so the answer can be corrected.
  public func changeAnswerButtonTapped() {
    step = checkIn.feeling == .good ? .feeling : .details
  }

  public func restButtonTapped() {
    onClose()
  }

  public func walkButtonTapped() async {
    guard case let .rest(reason) = step, reason.allowsWalk else { return }
    await perform(retry: .retryWalk) { [planClient, checkIn] in
      .started(try await planClient.startRecoveryWalk(checkIn))
    }
  }

  public func alertButtonTapped(_ action: CheckInAlertAction?) async {
    alert = nil
    switch action {
    case .retryStart: await start()
    case .retryWalk: await walkButtonTapped()
    case nil: break
    }
  }

  private func start() async {
    await perform(retry: .retryStart) { [planClient, userClient, gymClient, checkIn, gymID, session] in
      if session == .walk { return .started(try await planClient.startRecoveryWalk(checkIn)) }
      // Read again: the profile or the equipment may have changed since Today was loaded.
      let profile = try await userClient.fetchTrainingProfile()
      guard let gym = try await gymClient.fetchGym(gymID) else { throw GymDeleted() }
      return session == .easyWorkout
        ? try await planClient.startSecondWorkout(profile, gym, checkIn)
        : try await planClient.startWorkout(profile, gym, checkIn)
    }
  }

  private struct GymDeleted: Error {}

  private func perform(
    retry: CheckInAlertAction,
    _ operation: () async throws -> WorkoutStart
  ) async {
    guard !isStarting else { return }
    isStarting = true
    defer { isStarting = false }
    do {
      switch try await operation() {
      case let .started(workout): onStarted(workout)
      case let .restAdvised(reason): step = .rest(reason)
      }
    } catch is GymDeleted {
      await onOutdated()
    } catch PlanClientError.alreadyStarted {
      await onOutdated()
    } catch {
      logger.error("Starting failed: \(error)", category: .persistence)
      alert = .startFailed(retry: retry)
    }
  }
}
