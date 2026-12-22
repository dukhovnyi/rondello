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
@Suite(.dependencies {
  $0.date.now = .mockNow
  $0.uuid = .incrementing
})
struct AddGymModelTests {
  @Test func nameIsOptional() {
    let model = AddGymModel(gym: nil)
    #expect(model.canContinue)
    #expect(model.resolvedName == "My gym")
    model.name = "   "
    #expect(model.resolvedName == "My gym")
    model.name = " Box Poblenou "
    #expect(model.resolvedName == "Box Poblenou")
  }

  @Test func emptyNameSavesDefaultName() async {
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in saved.setValue(gym); return gym }
    } operation: {
      AddGymModel(gym: nil)
    }
    model.onContinue = { _ in }

    await model.continueButtonTapped()

    #expect(saved.value?.name == "My gym")
  }

  @Test func defaultsToRaceReadyTemplate() {
    #expect(AddGymModel(gym: nil).template == .raceReady)
  }

  @Test func createsGymWithTemplateEquipment() async {
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in
        saved.setValue(gym)
        return gym
      }
    } operation: {
      AddGymModel(gym: nil)
    }
    let reported = LockIsolated<Gym?>(nil)
    model.onContinue = { reported.setValue($0) }

    model.name = "  Hotel gym "
    model.templateTapped(.hotelOrHome)
    await model.continueButtonTapped()

    let expected = Gym(id: Gym.ID(UUID(0)), name: "Hotel gym", template: .hotelOrHome, createdAt: .mockNow, updatedAt: .mockNow)
    expectNoDifference(saved.value, expected)
    expectNoDifference(reported.value, expected)
  }

  @Test func editingKeepsIdAndManualTicksWhenTemplateUnchanged() async {
    var existing = Gym.mock(template: .raceReady)
    existing.equipment.remove(.sandbag)
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in
        saved.setValue(gym)
        return gym
      }
    } operation: {
      AddGymModel(gym: existing)
    }
    model.onContinue = { _ in }

    model.name = "Renamed"
    await model.continueButtonTapped()

    #expect(saved.value?.id == existing.id)
    #expect(saved.value?.name == "Renamed")
    #expect(saved.value?.equipment == existing.equipment)
  }

  @Test func editingWithNewTemplateResetsEquipment() async {
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in
        saved.setValue(gym)
        return gym
      }
    } operation: {
      AddGymModel(gym: .mock(template: .raceReady))
    }
    model.onContinue = { _ in }

    model.templateTapped(.empty)
    await model.continueButtonTapped()

    #expect(saved.value?.equipment == [])
  }

  @Test func saveFailureShowsAlert() async {
    let model = withDependencies {
      $0.gymClient.saveGym = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      AddGymModel(gym: nil)
    }
    model.onContinue = { _ in Issue.record("must not continue") }

    model.name = "Box"
    await model.continueButtonTapped()

    #expect(model.alert == .gymSaveFailed)
    #expect(model.name == "Box")
  }

  @Test func retryAfterFailureReusesTheSameNewId() async {
    let ids = LockIsolated<[Gym.ID]>([])
    let model = withDependencies {
      $0.gymClient.saveGym = { gym in
        ids.withValue { $0.append(gym.id) }
        if ids.value.count == 1 { throw DiskFull() }
        return gym
      }
      $0.logger.log = { _ in }
    } operation: {
      AddGymModel(gym: nil)
    }
    model.onContinue = { _ in }

    model.name = "Box"
    await model.continueButtonTapped()
    await model.alertButtonTapped(.retry)

    #expect(ids.value.count == 2)
  }
}

struct DiskFull: Error {}
