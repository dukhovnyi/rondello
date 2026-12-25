import DesignSystem
import Foundation
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `07 Equipment checklist` and `19b New gym · Equipment`.
public struct EquipmentChecklistView: View {
  @Bindable var model: EquipmentChecklistModel
  private let mode: GymSetupMode

  public init(model: EquipmentChecklistModel, mode: GymSetupMode = .firstGym) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(
      eyebrow: mode == .newGym ? "Step 2 of 2" : nil,
      title: "What's in \(model.gym.name)?",
      subtitle: mode == .firstGym ? model.gym.template.checklistHint : nil,
      titleStyle: .display3,
      subtitleStyle: .bodyS,
      spacing: CGFloat.ds.spacing.m
    ) {
      EquipmentPicker(model: model)
    } footer: {
      VStack(spacing: 6) {
        Text(model.selectedCount == 1 ? "1 item selected" : "\(model.selectedCount) items selected")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
        DSButton(mode == .newGym ? "Save gym" : "Continue") { Task { await model.saveButtonTapped() } }
          .disabled(model.isSaving)
      }
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

#Preview {
  EquipmentChecklistView(
    model: EquipmentChecklistModel(
      gym: Gym(
        id: Gym.ID(UUID(uuidString: "0B1E5C2A-3D4F-4A6B-8C9D-1E2F3A4B5C6D")!),
        name: "Box Poblenou",
        template: .raceReady,
        createdAt: Date(timeIntervalSince1970: 0),
        updatedAt: Date(timeIntervalSince1970: 0)
      )
    )
  )
}
