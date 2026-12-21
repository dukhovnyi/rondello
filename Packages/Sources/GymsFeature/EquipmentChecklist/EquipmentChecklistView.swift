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
      subtitle: "Ticked items are used in your plan."
    ) {
      filters
      ForEach(model.visibleGroups, id: \.self) { group in
        VStack(alignment: .leading, spacing: 0) {
          DSSectionLabel(group.title)
            .padding(.bottom, CGFloat.ds.spacing.s)
          ForEach(Equipment.inGroup(group), id: \.self) { item in
            Divider()
            row(item)
          }
          Divider()
        }
      }
    } footer: {
      DSButton("Save gym · \(model.selectedCount) items") { Task { await model.saveButtonTapped() } }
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
    return Toggle(isOn: Binding(get: { isOn }, set: { _ in model.equipmentToggled(item) })) {
      VStack(alignment: .leading, spacing: 2) {
        Text(item.title)
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(isOn ? Color.ds.text.primary : Color.ds.text.tertiary)
        if !isOn {
          Text("Not available")
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
        }
      }
      .padding(.vertical, CGFloat.ds.spacing.m)
    }
    .toggleStyle(.dsCheckbox)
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
