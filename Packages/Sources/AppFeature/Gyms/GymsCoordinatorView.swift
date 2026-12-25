import DesignSystem
import GymsFeature
import SwiftUI

struct GymsCoordinatorView: View {
  @Bindable var coordinator: GymsCoordinator

  var body: some View {
    NavigationStack(path: $coordinator.path) {
      GymsView(model: coordinator.root)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: GymsCoordinator.Path.self) { path in
          screen(for: path)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    .tint(Color.ds.text.primary)
  }

  @ViewBuilder private func screen(for path: GymsCoordinator.Path) -> some View {
    switch path {
    case let .addGym(model): newGymStep { AddGymView(model: model, mode: .newGym) }
    case let .equipment(model): newGymStep { EquipmentChecklistView(model: model, mode: .newGym) }
    case let .saved(model): GymSavedView(model: model).toolbar(.hidden, for: .navigationBar)
    case let .editGym(model): EditGymView(model: model)
    }
  }

  private func newGymStep(@ViewBuilder content: () -> some View) -> some View {
    content()
      .navigationTitle("New gym")
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button("Cancel") { coordinator.cancelNewGymButtonTapped() }
            .tint(Color.ds.nav.action)
        }
      }
  }
}

#Preview {
  GymsCoordinatorView(coordinator: GymsCoordinator())
}
