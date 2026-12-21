import AppUsageClient
import CasePaths
import Dependencies
import LoggerClient
import Models
import Observation
import SwiftUI
import SwiftUINavigation
import UserClient

/// Root of the app: bootstraps the local user and decides which flow is on screen.
///
/// Launch sequence: record the launch → ensure the local user exists → read onboarding progress →
/// show onboarding or the main flow. Everything is local, so this works with no network.
@Observable
public final class AppCoordinator {
  @CasePathable @dynamicMemberLookup
  public enum Flow: Equatable {
    case launching
    /// Placeholder until `OnboardingFeature`: will carry an `OnboardingCoordinator`.
    case onboarding(OnboardingProgress)
    /// Placeholder until the main tab shell: will carry a `MainTabCoordinator`.
    case main
    case launchFailed
  }

  @CasePathable @dynamicMemberLookup
  public enum Destination: Equatable {
    case alert(AlertState<AlertAction>)
  }

  public enum AlertAction: Equatable, Sendable {
    case retryGetStarted
  }

  public private(set) var flow: Flow = .launching
  public private(set) var user: UserProfile?
  public var destination: Destination?

  @ObservationIgnored @Dependency(\.userClient) private var userClient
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

  /// Temporary action of the onboarding placeholder.
  public func getStartedButtonTapped() async {
    do {
      _ = try await userClient.completeOnboarding()
      flow = .main
    } catch {
      logger.error("Completing onboarding failed: \(error)", category: .onboarding)
      destination = .alert(.completeOnboardingFailed)
    }
  }

  public func alertButtonTapped(_ action: AlertAction?) async {
    destination = nil
    switch action {
    case .retryGetStarted:
      await getStartedButtonTapped()
    case nil:
      break
    }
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
      flow = progress.isCompleted ? .main : .onboarding(progress)
    } catch {
      logger.error("Loading the local user failed: \(error)", category: .appLaunch)
      flow = .launchFailed
    }
  }
}

extension AlertState where Action == AppCoordinator.AlertAction {
  public static var completeOnboardingFailed: Self {
    AlertState {
      TextState("Couldn't save your progress")
    } actions: {
      ButtonState(action: .retryGetStarted) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Nothing you entered was lost. Please try again.")
    }
  }
}
