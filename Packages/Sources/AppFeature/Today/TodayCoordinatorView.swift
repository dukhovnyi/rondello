import DesignSystem
import GymsFeature
import OnboardingFeature
import PlanFeature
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
    case let .profile(path): ProfilePathView(path: path)
    case let .addGym(model): AddGymView(model: model)
    case let .equipment(model): EquipmentChecklistView(model: model)
    case let .workout(workout): WorkoutRecordView(workout: workout, isActive: false)
    case let .baselineTests(model): BaselineTestsView(model: model, mode: .editing)
    }
  }
}

#Preview {
  TodayCoordinatorView(coordinator: TodayCoordinator())
}
