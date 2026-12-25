import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import GymsFeature
import LoggerClient
import Models
import TestSupport
import Testing

@MainActor
@Suite(.dependencies {
  $0.date.now = .mockNow
  $0.uuid = .incrementing
})
struct ChooseGymModelTests {
  let box = Gym.mock(id: UUID(101), name: "Box")
  let hotel = Gym.mock(id: UUID(102), name: "Hotel")

  @Test func selectingSavesOnlyOnConfirm() async {
    let chosen = LockIsolated<[Gym.ID]>([])
    let result = LockIsolated<Gym?>(nil)
    let model = withDependencies { [box, hotel] in
      $0.gymClient.fetchGyms = { [box, hotel] }
      $0.gymClient.chooseGym = { id in chosen.withValue { $0.append(id) } }
    } operation: {
      ChooseGymModel(selectedID: box.id, plannedID: box.id)
    }
    model.onChosen = { result.setValue($0) }
    #expect(!model.canTrainHere)
    await model.task()
    #expect(model.canTrainHere)

    model.gymTapped(hotel.id)
    #expect(chosen.value.isEmpty)
    await model.trainHereButtonTapped()

    #expect(chosen.value == [hotel.id])
    #expect(result.value == hotel)
  }

  @Test func saveFailureKeepsTheSheetAndRetryWorks() async {
    let shouldFail = LockIsolated(true)
    let result = LockIsolated<Gym?>(nil)
    let model = withDependencies { [box] in
      $0.gymClient.fetchGyms = { [box] }
      $0.gymClient.chooseGym = { _ in if shouldFail.value { throw DiskFull() } }
      $0.logger.log = { _ in }
    } operation: {
      ChooseGymModel(selectedID: box.id, plannedID: nil)
    }
    model.onChosen = { result.setValue($0) }
    await model.task()

    await model.trainHereButtonTapped()
    #expect(model.alert != nil)
    #expect(result.value == nil)

    shouldFail.setValue(false)
    await model.alertButtonTapped(.retry)
    #expect(model.alert == nil)
    #expect(result.value == box)
  }

  @Test func loadFailureIsShownAndRecovers() async {
    let shouldFail = LockIsolated(true)
    let model = withDependencies { [box] in
      $0.gymClient.fetchGyms = {
        if shouldFail.value { throw DiskFull() }
        return [box]
      }
      $0.logger.log = { _ in }
    } operation: {
      ChooseGymModel(selectedID: nil, plannedID: nil)
    }
    await model.task()
    #expect(model.loadFailed)

    shouldFail.setValue(false)
    await model.task()
    #expect(!model.loadFailed)
    #expect(model.gyms == [box])
  }

  @Test func addedGymIsSelectedAfterItsChecklist() async throws {
    let model = withDependencies { [box] in
      $0.gymClient.fetchGyms = { [box] }
      $0.gymClient.saveGym = { $0 }
    } operation: {
      ChooseGymModel(selectedID: box.id, plannedID: box.id)
    }
    await model.task()

    model.addGymButtonTapped()
    model.addGymButtonTapped()
    #expect(model.path.count == 1)
    let addGym = try #require(model.path.last?.addGym)
    addGym.name = "Garage"
    await addGym.continueButtonTapped()

    let checklist = try #require(model.path.last?.equipment)
    checklist.equipmentToggled(.rower)
    await checklist.saveButtonTapped()

    #expect(model.path.isEmpty)
    #expect(model.gyms.map(\.name) == ["Box", "Garage"])
    #expect(model.gyms.last == checklist.gym)
    #expect(model.selectedID == checklist.gym.id)
  }

  @Test func cancelAsksToClose() {
    let model = ChooseGymModel(selectedID: nil, plannedID: nil)
    let cancelled = LockIsolated(false)
    model.onCancel = { cancelled.setValue(true) }
    model.cancelButtonTapped()
    #expect(cancelled.value)
  }
}
