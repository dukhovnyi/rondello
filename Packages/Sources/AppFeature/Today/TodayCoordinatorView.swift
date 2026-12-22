import DesignSystem
import OnboardingFeature
import SettingsFeature
import SwiftUI

struct TodayCoordinatorView: View {
  @Bindable var coordinator: TodayCoordinator

  var body: some View {
    NavigationStack(path: $coordinator.path) {
      TodayPlaceholderView { coordinator.profileButtonTapped() }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: TodayCoordinator.Path.self) { path in
          screen(for: path)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    .tint(Color.ds.text.primary)
  }

  @ViewBuilder private func screen(for path: TodayCoordinator.Path) -> some View {
    switch path {
    case let .profile(model): ProfileView(model: model)
    case let .goal(model): GoalView(model: model, mode: .editing)
    case let .startingPoint(model): StartingPointView(model: model, mode: .editing)
    case let .schedule(model): ScheduleView(model: model, mode: .editing)
    case let .limitations(model): LimitationsView(model: model, mode: .editing)
    }
  }
}

#Preview {
  TodayCoordinatorView(coordinator: TodayCoordinator())
}
