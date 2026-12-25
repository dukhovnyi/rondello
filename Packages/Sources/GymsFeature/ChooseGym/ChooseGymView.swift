import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `11a Today · Change gym`. "What changes today" arrives with plan generation.
public struct ChooseGymView: View {
  @Bindable var model: ChooseGymModel

  public init(model: ChooseGymModel) {
    self.model = model
  }

  public var body: some View {
    NavigationStack(path: $model.path) {
      list
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: ChooseGymModel.Path.self) { path in
          Group {
            switch path {
            case let .addGym(model): AddGymView(model: model)
            case let .equipment(model): EquipmentChecklistView(model: model)
            }
          }
          .navigationBarTitleDisplayMode(.inline)
        }
    }
    .tint(Color.ds.text.primary)
    .presentationDragIndicator(.visible)
    .task { await model.task() }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var list: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        VStack(alignment: .leading, spacing: 10) {
          Text("Train today at")
            .dsLabelStyle()
            .foregroundStyle(Color.ds.text.secondary)
          Text("Choose a gym")
            .dsTextStyle(.display3)
            .foregroundStyle(Color.ds.text.primary)
            .accessibilityAddTraits(.isHeader)
        }
        .padding(.bottom, CGFloat.ds.spacing.s)

        if model.loadFailed {
          DSBanner(
            "Couldn't load your gyms",
            message: "Your data is safe. Please try again.",
            kind: .warning,
            systemImage: "exclamationmark.triangle"
          )
          DSButton("Try again", variant: .outline) { Task { await model.task() } }
        }

        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          ForEach(model.gyms) { gym in
            DSOptionCard(
              "\(gym.name)",
              detail: detail(for: gym),
              isSelected: gym.id == model.selectedID,
              swatchSize: 20,
              swatch: { Image(systemName: "mappin.circle").foregroundStyle(Color.ds.text.primary) },
              action: { model.gymTapped(gym.id) }
            )
          }
          addGymButton
        }
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.top, CGFloat.ds.spacing.xl)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .safeAreaInset(edge: .bottom) { footer }
    .background(Color.ds.bg.canvas)
  }

  private func detail(for gym: Gym) -> LocalizedStringKey {
    let count = gym.equipment.count
    return gym.id == model.plannedID
      ? "Planned gym · ^[\(count) item](inflect: true)"
      : "^[\(count) item](inflect: true)"
  }

  private var addGymButton: some View {
    Button {
      model.addGymButtonTapped()
    } label: {
      Label("Add a gym", systemImage: "plus")
        .dsTextStyle(.bodyMSemibold)
        .foregroundStyle(Color.ds.text.primary)
        .frame(minHeight: CGFloat.ds.size.hitTarget)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }

  private var footer: some View {
    VStack(spacing: CGFloat.ds.spacing.xs) {
      DSButton("Train here today") { Task { await model.trainHereButtonTapped() } }
        .disabled(!model.canTrainHere)
      Button {
        model.cancelButtonTapped()
      } label: {
        Text("Cancel")
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(Color.ds.text.secondary)
          .frame(maxWidth: .infinity, minHeight: CGFloat.ds.size.hitTarget)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.top, CGFloat.ds.spacing.l)
    .background(Color.ds.bg.canvas)
  }
}

#Preview {
  ChooseGymView(model: ChooseGymModel(selectedID: nil, plannedID: nil))
}
