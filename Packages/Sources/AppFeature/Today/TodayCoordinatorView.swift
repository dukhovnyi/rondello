import DesignSystem
import GymsFeature
import OnboardingFeature
import PlanFeature
import SettingsFeature
import SwiftUI

struct TodayCoordinatorView: View {
  @Bindable var coordinator: TodayCoordinator

  var body: some View {
    NavigationStack(path: $coordinator.path) {
      TodayView(model: coordinator.root)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: TodayCoordinator.Path.self) { path in
          screen(for: path)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    .tint(Color.ds.text.primary)
    .sheet(item: $coordinator.chooseGym) { ChooseGymView(model: $0) }
  }

  @ViewBuilder private func screen(for path: TodayCoordinator.Path) -> some View {
    switch path {
    case let .profile(model): ProfileView(model: model)
    case let .goal(model): GoalView(model: model, mode: .editing)
    case let .startingPoint(model): StartingPointView(model: model, mode: .editing)
    case let .schedule(model): ScheduleView(model: model, mode: .editing)
    case let .limitations(model): LimitationsView(model: model, mode: .editing)
    case let .addGym(model): AddGymView(model: model)
    case let .equipment(model): EquipmentChecklistView(model: model)
    case let .baselineTests(model): BaselineTestsView(model: model, mode: .editing)
    }
  }
}

#Preview {
  TodayCoordinatorView(coordinator: TodayCoordinator())
}
