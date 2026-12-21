import DesignSystem
import GymsFeature
import Models
import OnboardingFeature
import SwiftUI
import SwiftUINavigation

struct OnboardingCoordinatorView: View {
  @Bindable var coordinator: OnboardingCoordinator

  var body: some View {
    DSFadeStack(path: coordinator.path) {
      WelcomeView(model: coordinator.welcome)
    } destination: { path in
      screen(for: path)
        .safeAreaInset(edge: .top, spacing: 0) {
          if let step = path.step {
            DSProgressHeader(step: step.number, total: OnboardingStep.allCases.count) {
              coordinator.backButtonTapped()
            }
            .padding(.horizontal, CGFloat.ds.spacing.l)
            .padding(.vertical, CGFloat.ds.spacing.s)
            .background(Color.ds.bg.canvas)
          }
        }
    }
    .background(Color.ds.bg.canvas)
    .alert($coordinator.alert) { action in await coordinator.alertButtonTapped(action) }
  }

  @ViewBuilder private func screen(for path: OnboardingCoordinator.Path) -> some View {
    switch path {
    case let .intro(model): IntroView(model: model)
    case let .goal(model): GoalView(model: model)
    case let .startingPoint(model): StartingPointView(model: model)
    case let .schedule(model): ScheduleView(model: model)
    case let .limitations(model): LimitationsView(model: model)
    case let .addGym(model): AddGymView(model: model)
    case let .equipment(model): EquipmentChecklistView(model: model)
    case let .baselineTests(model): BaselineTestsView(model: model)
    }
  }
}
