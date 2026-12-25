import CasePaths
import Dependencies
import Foundation
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation
import UserClient

/// Today: the date, the gym the user trains at, and what to do next.
@Observable
public final class TodayModel: HashableObject {
  /// What fills the screen under the header.
  @CasePathable
  public enum Content: Equatable {
    case loading
    case failed
    /// Figma `11b`: the user skipped the gym step.
    case noGym(TrainingProfile)
    /// Figma `11c`: there is a gym but no workout. Today's workout joins once plans exist.
    case noPlan(Gym, TrainingProfile)
  }

  /// `nil` until the screen appears.
  public private(set) var date: Date?
  public private(set) var gym: Gym?
  public private(set) var trainingProfile = TrainingProfile.empty
  /// False until the first load succeeds: a failed load must not look like "no gym yet".
  public private(set) var isLoaded = false
  private var loadFailed = false
  public private(set) var isSaving = false
  public var alert: AlertState<TodayAlertAction>?

  public var onProfile: () -> Void = unimplemented("TodayModel.onProfile")
  /// Asks to choose a gym; passes the current one and the one the plan is built for.
  public var onChooseGym: (_ selected: Gym.ID?, _ planned: Gym.ID?) -> Void =
    unimplemented("TodayModel.onChooseGym")
  public var onAddGym: () -> Void = unimplemented("TodayModel.onAddGym")
  public var onBaselineTests: (TrainingProfile) -> Void = unimplemented("TodayModel.onBaselineTests")

  @ObservationIgnored @Dependency(\.date.now) private var now
  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.uuid) private var uuid
  @ObservationIgnored @Dependency(\.logger) private var logger

  private var plannedGymID: Gym.ID?

  public init() {}

  public var content: Content {
    guard isLoaded else { return loadFailed ? .failed : .loading }
    guard let gym else { return .noGym(trainingProfile) }
    return .noPlan(gym, trainingProfile)
  }

  /// Runs whenever the screen appears or the app becomes active, so the date is never yesterday's.
  public func refresh() async {
    date = now
    do {
      plannedGymID = try await userClient.fetchUser()?.homeGymID
      trainingProfile = try await userClient.fetchTrainingProfile()
      gym = try await defaultGym()
      isLoaded = true
      loadFailed = false
    } catch is CancellationError {
      return
    } catch {
      logger.error("Loading Today failed: \(error)", category: .persistence)
      loadFailed = true
    }
  }

  public func retryButtonTapped() async {
    loadFailed = false
    await refresh()
  }

  public func profileButtonTapped() {
    onProfile()
  }

  /// With no gym there is nothing to choose from, so it goes straight to adding one.
  public func gymButtonTapped() {
    guard let gym else { return onAddGym() }
    onChooseGym(gym.id, plannedGymID)
  }

  public func addGymButtonTapped() {
    onAddGym()
  }

  /// "No gym? Use bodyweight & running".
  public func withoutGymButtonTapped() async {
    guard gym == nil, !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      let saved = try await gymClient.saveGym(.bodyweightAndRunning(id: Gym.ID(uuid()), now: now))
      await gymAdded(saved)
    } catch {
      logger.error("Saving the no-gym choice failed: \(error)", category: .persistence)
      alert = .withoutGymFailed
    }
  }

  public func alertButtonTapped(_ action: TodayAlertAction?) async {
    alert = nil
    if action == .retryWithoutGym { await withoutGymButtonTapped() }
  }

  /// Plan generation does not exist yet: say so instead of pretending to build one.
  public func buildPlanButtonTapped() {
    alert = .planNotAvailable
  }

  public func baselineTestsButtonTapped() {
    onBaselineTests(trainingProfile)
  }

  public func trainingProfileSaved(_ profile: TrainingProfile) {
    trainingProfile = profile
  }

  /// The first gym: it is where the user trains today and the one the plan is built for.
  public func gymAdded(_ gym: Gym) async {
    self.gym = gym
    guard plannedGymID != gym.id else { return }
    do {
      guard var user = try await userClient.fetchUser() else { return }
      user.homeGymID = gym.id
      plannedGymID = try await userClient.updateUser(user).homeGymID
    } catch {
      // The gym itself is saved, and Today falls back to it.
      logger.error("Setting home gym failed: \(error)", category: .persistence)
    }
  }

  public func gymChosen(_ gym: Gym) {
    self.gym = gym
  }

  /// Where the user trained last, then the gym the plan is built for, then any gym.
  ///
  /// There is no workout log yet, so the last "Train here today" stands in for the last workout.
  /// Once `WorkoutLogClient` exists, the last logged workout's gym goes here, after a choice made today.
  private func defaultGym() async throws -> Gym? {
    for id in [try await gymClient.lastChosenGymID(), plannedGymID].compactMap({ $0 }) {
      if let gym = try await gymClient.fetchGym(id) { return gym }
    }
    return try await gymClient.fetchGyms().first
  }
}
