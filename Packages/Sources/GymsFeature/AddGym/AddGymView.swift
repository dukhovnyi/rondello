import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct AddGymView: View {
  @Bindable var model: AddGymModel

  public init(model: AddGymModel) {
    self.model = model
  }

  public var body: some View {
    DSStepScreen(
      title: "Add your gym",
      subtitle: "Your plan only uses what this gym has. You can add more gyms later.",
      spacing: CGFloat.ds.spacing.m
    ) {
      DSTextField("Gym name (optional)", text: $model.name, placeholder: "My gym")
        .textInputAutocapitalization(.words)
        .submitLabel(.done)

      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        DSSectionLabel("Start from a template")
        ForEach(GymTemplate.allCases, id: \.self) { template in
          DSOptionCard(
            template.title,
            detail: template.detail,
            isSelected: model.template == template,
            swatch: { TemplateSwatch(template: template) },
            action: { model.templateTapped(template) }
          )
        }
      }
    } footer: {
      DSButton("Continue") { Task { await model.continueButtonTapped() } }
        .disabled(!model.canContinue)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

private struct TemplateSwatch: View {
  let template: GymTemplate

  var body: some View {
    RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous)
      .fill(fill)
  }

  private var fill: DSColorToken {
    switch template {
    case .functionalBox: Color.ds.category.metcon
    case .raceReady: Color.ds.category.engine
    case .hotelOrHome: Color.ds.category.strength
    case .empty: Color.ds.bg.sunken
    }
  }
}

#Preview {
  AddGymView(model: AddGymModel(gym: nil))
}
