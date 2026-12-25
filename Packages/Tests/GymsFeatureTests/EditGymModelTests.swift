import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import GymsFeature
import LoggerClient
import Models
import TestSupport
import Testing
import UserClient

@MainActor
struct EditGymModelTests {
  let gym = Gym.mock(equipment: [.rower, .bench])

  @Test func countsChangesAgainstTheSavedGym() {
    let model = EditGymModel(gym: gym, isActive: false)
    #expect(model.changeCount == 0)
    #expect(!model.canSave)

    model.equipmentToggled(.rower)
    model.equipmentToggled(.skiErg)
    model.name = "New name"
    #expect(model.changeCount == 3)
    #expect(model.canSave)

    model.equipmentToggled(.rower)
    model.equipmentToggled(.skiErg)
    model.name = "  \(gym.name) "
    #expect(model.changeCount == 0)
  }

  @Test func nameIsRequired() {
    let model = EditGymModel(gym: gym, isActive: false)
    model.name = "  "
    #expect(model.isNameMissing)
    #expect(!model.canSave)
  }

  @Test func savesNameAndEquipmentAndKeepsTheRest() async {
    let result = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.saveGym = { $0 }
    } operation: {
      EditGymModel(gym: gym, isActive: false)
    }
    model.onSaved = { result.setValue($0) }
    model.name = " Garage "
    model.equipmentToggled(.bench)

    await model.saveButtonTapped()

    var expected = gym
    expected.name = "Garage"
    expected.equipment = [.rower]
    #expect(result.value == expected)
  }

  @Test func failedSaveKeepsChangesAndCanBeRetried() async {
    let shouldFail = LockIsolated(true)
    let saved = LockIsolated(false)
    let model = withDependencies {
      $0.gymClient.saveGym = {
        if shouldFail.value { throw DiskFull() }
        return $0
      }
      $0.logger.log = { _ in }
    } operation: {
      EditGymModel(gym: gym, isActive: false)
    }
    model.onSaved = { _ in saved.setValue(true) }
    model.equipmentToggled(.skiErg)

    await model.saveButtonTapped()
    #expect(model.alert != nil)
    #expect(model.changeCount == 1)

    shouldFail.setValue(false)
    await model.alertButtonTapped(.retrySave)
    #expect(saved.value)
  }

  @Test func cancelAsksOnlyWhenThereAreChanges() async {
    let cancels = LockIsolated(0)
    let model = EditGymModel(gym: gym, isActive: false)
    model.onCancel = { cancels.withValue { $0 += 1 } }

    model.cancelButtonTapped()
    #expect(cancels.value == 1)

    model.equipmentToggled(.skiErg)
    model.cancelButtonTapped()
    #expect(cancels.value == 1)
    #expect(model.alert != nil)

    await model.alertButtonTapped(.confirmDiscard)
    #expect(cancels.value == 2)
  }

  @Test(arguments: [true, false])
  func deletingClearsThePlanGymOnlyWhenItIsThisOne(isActive: Bool) async {
    let other = Gym.ID(UUID(7))
    let user = LockIsolated(UserProfile.mock(homeGymID: isActive ? gym.id : other))
    let deleted = LockIsolated<[Gym.ID]>([])
    let reported = LockIsolated<Gym.ID?>(nil)
    let model = withDependencies {
      $0.gymClient.deleteGym = { id in deleted.withValue { $0.append(id) } }
      $0.userClient.fetchUser = { user.value }
      $0.userClient.updateUser = { user.setValue($0); return $0 }
    } operation: {
      EditGymModel(gym: gym, isActive: isActive)
    }
    model.onDeleted = { reported.setValue($0) }

    model.deleteButtonTapped()
    #expect(model.alert != nil)
    #expect(deleted.value.isEmpty)
    await model.alertButtonTapped(.confirmDelete)

    #expect(deleted.value == [gym.id])
    #expect(reported.value == gym.id)
    #expect(user.value.homeGymID == (isActive ? nil : other))
  }

  @Test func failedDeleteStaysOnTheScreen() async {
    let model = withDependencies {
      $0.gymClient.deleteGym = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      EditGymModel(gym: gym, isActive: false)
    }
    model.onDeleted = { _ in Issue.record("must not report a deletion") }
    await model.alertButtonTapped(.confirmDelete)
    #expect(model.alert != nil)
  }
}
