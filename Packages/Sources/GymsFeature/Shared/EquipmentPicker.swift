import DesignSystem
import EquipmentUI
import Models
import SwiftUI

/// Filter chips and a grid of tiles per equipment group. Shared by the new-gym checklist and Edit gym.
struct EquipmentPicker<Model: EquipmentEditing>: View {
  let model: Model
  /// "Engine · 5 of 7" instead of "Engine".
  var showsCounts = false
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  var body: some View {
    filters
    ForEach(model.visibleGroups, id: \.self) { group in
      header(of: group)
      grid(of: group)
    }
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

  private func header(of group: EquipmentGroup) -> some View {
    HStack(spacing: CGFloat.ds.spacing.s) {
      DSSectionLabel(title(of: group))
      Spacer(minLength: 0)
      Button {
        model.selectAllTapped(in: group)
      } label: {
        Text(model.isEverythingSelected(in: group) ? "Clear all" : "Select all")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.brand)
          // A 44 pt target without moving the layout.
          .padding(13)
          .contentShape(Rectangle())
          .padding(-13)
      }
      .buttonStyle(.plain)
      .accessibilityHint(Text(group.title))
    }
  }

  private func title(of group: EquipmentGroup) -> LocalizedStringKey {
    guard showsCounts else { return group.title }
    return "\(Text(group.title)) · \(model.selectedCount(in: group)) of \(Equipment.inGroup(group).count)"
  }

  private func grid(of group: EquipmentGroup) -> some View {
    // Three tiles in a row on every iPhone; two when the text is very large.
    let column = GridItem(
      .adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 150 : 100),
      spacing: 10,
      alignment: .top
    )
    return LazyVGrid(columns: [column], spacing: 10) {
      ForEach(Equipment.inGroup(group), id: \.self) { item in
        DSEquipmentTile(item.title, glyph: item.glyph, isSelected: model.isSelected(item)) {
          model.equipmentToggled(item)
        }
      }
    }
  }
}
