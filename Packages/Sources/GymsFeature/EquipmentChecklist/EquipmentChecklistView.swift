import DesignSystem
import Foundation
import Models
import SwiftUI
import SwiftUINavigation

public struct EquipmentChecklistView: View {
  @Bindable var model: EquipmentChecklistModel

  public init(model: EquipmentChecklistModel) {
    self.model = model
  }

  public var body: some View {
    DSStepScreen(
      title: "What's in \(model.gym.name)?",
      subtitle: "Ticked from your template. Untick what your gym doesn't have, or carry on and fix it later.",
      titleStyle: .display3,
      subtitleStyle: .bodyS,
      spacing: 10
    ) {
      filters
      VStack(alignment: .leading, spacing: 0) {
        ForEach(model.visibleGroups, id: \.self) { group in
          DSSectionLabel(group.title)
            .padding(.top, 14)
            .padding(.bottom, 2)
          ForEach(Equipment.inGroup(group), id: \.self) { item in
            row(item)
          }
        }
      }
    } footer: {
      DSButton("Looks right · \(model.selectedCount) items") { Task { await model.saveButtonTapped() } }
        .disabled(model.isSaving)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var filters: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: CGFloat.ds.spacing.s) {
        DSChip("All", isSelected: model.filter == nil) { model.filterTapped(nil) }
        ForEach(EquipmentGroup.allCases, id: \.self) { group in
          DSChip(group.filterTitle, isSelected: model.filter == group) { model.filterTapped(group) }
        }
      }
    }
    .scrollClipDisabled()
  }

  private func row(_ item: Equipment) -> some View {
    let isOn = model.isSelected(item)
    return DSEquipmentRow(item.title, detail: isOn ? nil : "Not available", isOn: isOn) {
      model.equipmentToggled(item)
    }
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
