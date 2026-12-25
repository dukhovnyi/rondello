import Models
import Observation

/// A model whose screen shows the equipment checklist (``EquipmentPicker``).
public protocol EquipmentEditing: AnyObject, Observable {
  var equipment: Set<Equipment> { get set }
  /// `nil` shows every group.
  var filter: EquipmentGroup? { get set }
}

extension EquipmentEditing {
  public var visibleGroups: [EquipmentGroup] {
    filter.map { [$0] } ?? EquipmentGroup.allCases
  }

  public var selectedCount: Int { equipment.count }

  public func selectedCount(in group: EquipmentGroup) -> Int {
    equipment.intersection(Equipment.inGroup(group)).count
  }

  public func isSelected(_ item: Equipment) -> Bool {
    equipment.contains(item)
  }

  public func filterTapped(_ group: EquipmentGroup?) {
    filter = group
  }

  public func equipmentToggled(_ item: Equipment) {
    equipment.formSymmetricDifference([item])
  }

  public func isEverythingSelected(in group: EquipmentGroup) -> Bool {
    equipment.isSuperset(of: Equipment.inGroup(group))
  }

  /// "Select all" ticks the whole group; once everything is ticked it clears the group.
  public func selectAllTapped(in group: EquipmentGroup) {
    if isEverythingSelected(in: group) {
      equipment.subtract(Equipment.inGroup(group))
    } else {
      equipment.formUnion(Equipment.inGroup(group))
    }
  }
}
