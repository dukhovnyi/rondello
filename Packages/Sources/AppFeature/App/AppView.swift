import DesignSystem
import SwiftUI
import SwiftUINavigation

public struct AppView: View {
  @Bindable private var coordinator: AppCoordinator
  @Environment(\.scenePhase) private var scenePhase

  public init(coordinator: AppCoordinator) {
    self.coordinator = coordinator
  }

  public var body: some View {
    content
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.ds.bg.canvas)
      .alert($coordinator.destination.alert) { action in
        await coordinator.alertButtonTapped(action)
      }
      .task { await coordinator.task() }
      .task(id: scenePhase) { await coordinator.scenePhaseChanged(to: scenePhase) }
  }

  @ViewBuilder private var content: some View {
    switch coordinator.flow {
    case .launching:
      LaunchView()
    case let .onboarding(progress):
      OnboardingPlaceholderView(progress: progress) {
        Task { await coordinator.getStartedButtonTapped() }
      }
    case .main:
      HomePlaceholderView(displayName: coordinator.user?.displayName)
    case .launchFailed:
      LaunchFailedView {
        Task { await coordinator.retryButtonTapped() }
      }
    }
  }
}

#Preview {
  AppView(coordinator: AppCoordinator(appVersion: "1.0"))
    .designSystem(theme: .ronda, appearance: .system)
}
