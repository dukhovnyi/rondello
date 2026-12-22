import AppUsageClient
import CasePaths
import Dependencies
import GymClient
import LoggerClient
import Models
import Observation
import SwiftUI
import SwiftUINavigation
import UserClient

/// Root of the app: bootstraps the local user and decides which flow is on screen.
///
/// Launch sequence: record the launch → ensure the local user exists → read onboarding progress →
/// show onboarding (resumed where it stopped) or the main flow. Everything is local, so this works
/// with no network.
@Observable
public final class AppCoordinator {
  @CasePathable @dynamicMemberLookup
  public enum Flow: Equatable {
    case launching
    case onboarding(OnboardingCoordinator)
    case main(MainTabCoordinator)
    case launchFailed
  }

  public private(set) var flow: Flow = .launching
  public private(set) var user: UserProfile?

  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.appUsageClient) private var appUsageClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  private let appVersion: String
  private var hasRecordedLaunch = false

  public init(appVersion: String) {
    self.appVersion = appVersion
  }

  public func task() async {
    if !hasRecordedLaunch {
      hasRecordedLaunch = true
      // Bookkeeping must never block the user from training: log and carry on.
      do {
        _ = try await appUsageClient.recordLaunch(appVersion)
      } catch {
        logger.error("Recording launch failed: \(error)", category: .persistence)
      }
    }
    await loadUser()
  }

  public func retryButtonTapped() async {
    flow = .launching
    await loadUser()
  }

  public func scenePhaseChanged(to phase: ScenePhase) async {
    guard phase == .active || phase == .background else { return }
    do {
      try await appUsageClient.recordActivity()
    } catch {
      logger.error("Recording activity failed: \(error)", category: .persistence)
    }
  }

  private func loadUser() async {
    do {
      let user = try await userClient.ensureUser()
      let progress = try await userClient.onboardingProgress()
      self.user = user
      if progress.isCompleted {
        flow = .main(makeMain())
      } else {
        let profile = try await userClient.fetchTrainingProfile()
        var gym: Gym?
        if let homeGymID = user.homeGymID {
          gym = try await gymClient.fetchGym(homeGymID)
        }
        flow = .onboarding(makeOnboarding(user: user, progress: progress, profile: profile, gym: gym))
      }
    } catch {
      logger.error("Loading the local user failed: \(error)", category: .appLaunch)
      flow = .launchFailed
    }
  }

  private func makeOnboarding(
    user: UserProfile,
    progress: OnboardingProgress,
    profile: TrainingProfile,
    gym: Gym?
  ) -> OnboardingCoordinator {
    let coordinator = withDependencies(from: self) {
      OnboardingCoordinator(user: user, progress: progress, profile: profile, gym: gym)
    }
    coordinator.onFinished = { [weak self] in
      guard let self else { return }
      flow = .main(makeMain())
    }
    return coordinator
  }

  private func makeMain() -> MainTabCoordinator {
    withDependencies(from: self) { MainTabCoordinator() }
  }
}
