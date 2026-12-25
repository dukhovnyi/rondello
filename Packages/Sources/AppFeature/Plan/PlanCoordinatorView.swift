import DesignSystem
import PlanFeature
import SwiftUI

struct PlanCoordinatorView: View {
  @Bindable var coordinator: PlanCoordinator

  var body: some View {
    NavigationStack(path: $coordinator.path) {
      PlanView(model: coordinator.root)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: PlanCoordinator.Path.self) { path in
          Group {
            switch path {
            case let .profile(path): ProfilePathView(path: path)
            case let .workout(workout, isActive): WorkoutRecordView(workout: workout, isActive: isActive)
            }
          }
          .navigationBarTitleDisplayMode(.inline)
        }
    }
    .tint(Color.ds.text.primary)
  }
}

#Preview {
  PlanCoordinatorView(coordinator: PlanCoordinator())
}
