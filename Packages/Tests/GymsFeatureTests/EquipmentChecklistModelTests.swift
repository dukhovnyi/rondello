import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import GymsFeature
import Models
import TestSupport
import Testing

@MainActor
struct EquipmentChecklistModelTests {
  @Test func toggleAddsAndRemoves() {
    let model = EquipmentChecklistModel(gym: .mock(template: .empty))
    model.equipmentToggled(.rower)
    #expect(model.isSelected(.rower))
    #expect(model.selectedCount == 1)
    model.equipmentToggled(.rower)
    #expect(!model.isSelected(.rower))
  }

  @Test func filterShowsOneGroup() {
    let model = EquipmentChecklistModel(gym: .mock())
    #expect(model.visibleGroups == EquipmentGroup.allCases)
    model.filterTapped(.raceStations)
    #expect(model.visibleGroups == [.raceStations])
    model.filterTapped(nil)
    #expect(model.visibleGroups == EquipmentGroup.allCases)
  }

  @Test func saveWritesTicksAndReportsGym() async {
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in
        saved.setValue(gym)
        return gym
      }
    } operation: {
      EquipmentChecklistModel(gym: .mock(template: .empty))
    }
    let reported = LockIsolated<Gym?>(nil)
    model.onSaved = { reported.setValue($0) }

    model.equipmentToggled(.kettlebells)
    await model.saveButtonTapped()

    #expect(saved.value?.equipment == [.kettlebells])
    #expect(reported.value?.equipment == [.kettlebells])
  }

  @Test func saveFailureKeepsTicksAndShowsAlert() async {
    let model = withDependencies {
      $0.gymClient.saveGym = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      EquipmentChecklistModel(gym: .mock(template: .empty))
    }
    model.onSaved = { _ in Issue.record("must not report") }

    model.equipmentToggled(.kettlebells)
    await model.saveButtonTapped()

    #expect(model.alert == .gymSaveFailed)
    #expect(model.isSelected(.kettlebells))
  }
}
