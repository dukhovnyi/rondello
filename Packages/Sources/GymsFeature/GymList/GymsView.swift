import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `19 Gyms`. A `List` only for the swipe action; rows draw their own surface.
public struct GymsView: View {
  @Bindable var model: GymsModel

  public init(model: GymsModel) {
    self.model = model
  }

  public var body: some View {
    List {
      Group {
        header
          .padding(.top, CGFloat.ds.spacing.s)
          .padding(.bottom, 18)
        content
      }
      .listRowInsets(EdgeInsets(top: 0, leading: CGFloat.ds.spacing.margin, bottom: 0, trailing: CGFloat.ds.spacing.margin))
      .listRowSeparator(.hidden)
      .listRowBackground(Color.clear)
    }
    .listStyle(.plain)
    .environment(\.defaultMinListRowHeight, 0)
    .scrollContentBackground(.hidden)
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if model.loadState == .loaded {
        DSButton("Add a gym", trailingSystemImage: "plus") { model.addGymButtonTapped() }
          .padding(.horizontal, CGFloat.ds.spacing.margin)
          .padding(.vertical, CGFloat.ds.spacing.l)
          .background { DSEdgeFade(edge: .bottom).ignoresSafeArea(edges: .bottom) }
      }
    }
    .dsStatusBarFade()
    .background(Color.ds.bg.canvas)
    .task { await model.task() }
    .sheet(item: $model.destination.details) { GymDetailsView(model: $0) }
    .alert($model.destination.alert) { action in await model.alertButtonTapped(action) }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Your gyms")
        .dsLabelStyle()
        .foregroundStyle(Color.ds.text.secondary)
      Text("Gyms")
        .dsTextStyle(.display2)
        .foregroundStyle(Color.ds.text.primary)
        .accessibilityAddTraits(.isHeader)
    }
  }

  @ViewBuilder private var content: some View {
    switch model.loadState {
    case .loading:
      EmptyView()
    case .failed:
      VStack(spacing: CGFloat.ds.spacing.m) {
        DSBanner(
          "Couldn't load your gyms",
          message: "Your data is safe. Please try again.",
          kind: .warning,
          systemImage: "exclamationmark.triangle"
        )
        DSButton("Try again", variant: .outline, trailingSystemImage: "arrow.clockwise") {
          Task { await model.retryButtonTapped() }
        }
      }
    case .loaded:
      if let gym = model.activeGym {
        activeCard(gym)
      }
      otherGyms
      DSBanner(message: hint)
    }
  }

  private var hint: LocalizedStringKey {
    if model.gyms.isEmpty {
      "No gyms yet. Add the place where you train: your plan uses only the equipment it has."
    } else if model.activeGym == nil {
      "No active gym. Tap a gym and choose “Train here from now on” to build your plan for it."
    } else {
      "Tap a gym to see its equipment, make it your gym or edit it."
    }
  }

  private func activeCard(_ gym: Gym) -> some View {
    DSFeaturedCard(
      tag: "Active",
      title: "\(gym.name)",
      detail: gym.summary,
      hint: "Your plan is built for this gym"
    ) {
      model.gymTapped(gym.id)
    }
    .contextMenu { editButton(gym) }
    .padding(.bottom, 10)
  }

  private var otherGyms: some View {
    let gyms = model.otherGyms
    return ForEach(gyms) { gym in
      DSIconRow(
        "\(gym.name)",
        detail: gym.summary,
        systemImage: "mappin.circle",
        isFirst: gym.id == gyms.first?.id,
        isLast: gym.id == gyms.last?.id
      ) {
        model.gymTapped(gym.id)
      }
      .contextMenu {
        Button("Train here from now on", systemImage: "checkmark.circle") {
          Task { await model.trainHereTapped(gym.id) }
        }
        editButton(gym)
      }
      .swipeActions(edge: .trailing, allowsFullSwipe: false) {
        Button("Edit", systemImage: "pencil") { model.editGymTapped(gym.id) }
          .tint(Color.ds.brand.dark)
      }
      .padding(.bottom, gym.id == gyms.last?.id ? 10 : 0)
    }
  }

  private func editButton(_ gym: Gym) -> some View {
    Button("Edit gym", systemImage: "pencil") { model.editGymTapped(gym.id) }
  }
}

#Preview {
  GymsView(model: GymsModel())
}
