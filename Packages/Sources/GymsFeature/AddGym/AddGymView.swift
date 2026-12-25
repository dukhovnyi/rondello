import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `06 Add gym` and `19a New gym · Name`.
public struct AddGymView: View {
  @Bindable var model: AddGymModel

  private let mode: GymSetupMode

  public init(model: AddGymModel, mode: GymSetupMode = .firstGym) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(
      eyebrow: mode == .newGym ? "Step 1 of 2" : nil,
      title: mode == .newGym ? "Where do you train?" : "Add your gym"
    ) {
      DSTextField("Gym name", text: $model.name, placeholder: "My gym", helper: "Only you see this")
        .textInputAutocapitalization(.words)
        .submitLabel(.done)
      DSSectionLabel("What kind of gym is it?")
      DSFlowLayout {
        ForEach(GymTemplate.choices, id: \.self) { template in
          DSChip(template.title, isSelected: model.template == template) {
            model.templateTapped(template)
          }
        }
      }
      DSBanner(
        message: mode == .newGym
          ? "We'll pre-tick the usual equipment for this type. You can change everything on the next step."
          : """
          We'll pre-tick the usual equipment for this type. You just fix the list. \
          Weights and details can wait.
          """
      )
    } footer: {
      VStack(spacing: 2) {
        DSButton(mode == .newGym ? "Next: equipment" : "Continue") { Task { await model.continueButtonTapped() } }
        if model.onSetUpLater != nil {
          DSButton("Set up later", variant: .ghost, size: .small, trailingSystemImage: nil) {
            Task { await model.setUpLaterButtonTapped() }
          }
        }
      }
      .disabled(!model.canContinue)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

#Preview {
  AddGymView(model: AddGymModel(gym: nil))
}
