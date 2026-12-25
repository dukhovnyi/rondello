import AppFeature
import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import LoggerClient
import Models
import TestSupport
import Testing
import UserClient

@MainActor
struct GymsCoordinatorTests {
  let box = Gym.mock(id: UUID(101), name: "Box")
  let saved = LockIsolated<[Gym]>([])

  private func loadedCoordinator(gyms: [Gym]) async -> GymsCoordinator {
    let user = LockIsolated(UserProfile.mock(homeGymID: gyms.first?.id))
    let coordinator = withDependencies { [saved] in
      $0.uuid = .incrementing
      $0.date.now = .mockNow
      $0.gymClient.fetchGyms = { gyms }
      $0.gymClient.saveGym = { gym in
        saved.withValue { $0.append(gym) }
        return gym
      }
      $0.gymClient.chooseGym = { _ in }
      $0.gymClient.deleteGym = { _ in }
      $0.userClient.fetchUser = { user.value }
      $0.userClient.updateUser = { user.setValue($0); return $0 }
    } operation: {
      GymsCoordinator()
    }
    await coordinator.root.task()
    return coordinator
  }

  @Test func newGymIsSavedOnceAfterItsChecklistAndCanBecomeActive() async throws {
    let coordinator = await loadedCoordinator(gyms: [box])
    coordinator.root.addGymButtonTapped()
    coordinator.root.addGymButtonTapped()
    #expect(coordinator.path.count == 1)
    let addGym = try #require(coordinator.path.last?.addGym)
    addGym.name = "Garage"
    await addGym.continueButtonTapped()
    #expect(saved.value.isEmpty)

    let checklist = try #require(coordinator.path.last?.equipment)
    await checklist.saveButtonTapped()
    #expect(saved.value.map(\.name) == ["Garage"])
    #expect(coordinator.path.count == 1)
    let confirmation = try #require(coordinator.path.last?.saved)
    #expect(!confirmation.isActive)
    #expect(coordinator.root.activeGym == box)

    await confirmation.trainHereButtonTapped()
    #expect(coordinator.path.isEmpty)
    #expect(coordinator.root.activeGym == checklist.gym)
    #expect(coordinator.root.otherGyms == [box])
  }

  @Test func firstGymIsActiveWithoutAsking() async throws {
    let coordinator = await loadedCoordinator(gyms: [])
    coordinator.root.addGymButtonTapped()
    await (try #require(coordinator.path.last?.addGym)).continueButtonTapped()
    await (try #require(coordinator.path.last?.equipment)).saveButtonTapped()

    #expect(try #require(coordinator.path.last?.saved).isActive)
    #expect(coordinator.root.activeGym != nil)
  }

  @Test func cancellingANewGymSavesNothing() async throws {
    let coordinator = await loadedCoordinator(gyms: [box])
    coordinator.root.addGymButtonTapped()
    await (try #require(coordinator.path.last?.addGym)).continueButtonTapped()

    coordinator.cancelNewGymButtonTapped()

    #expect(coordinator.path.isEmpty)
    #expect(saved.value.isEmpty)
    #expect(coordinator.root.gyms == [box])
  }

  @Test func goingBackToTheNameKeepsTheTicksUnlessTheKindChanges() async throws {
    let coordinator = await loadedCoordinator(gyms: [box])
    coordinator.root.addGymButtonTapped()
    let addGym = try #require(coordinator.path.last?.addGym)
    addGym.templateTapped(.hotel)
    await addGym.continueButtonTapped()
    try #require(coordinator.path.last?.equipment).equipmentToggled(.rower)

    coordinator.path.removeLast()
    addGym.name = "Fixed name"
    await addGym.continueButtonTapped()
    let second = try #require(coordinator.path.last?.equipment)
    #expect(second.gym.name == "Fixed name")
    #expect(second.isSelected(.rower))

    coordinator.path.removeLast()
    addGym.templateTapped(.outdoors)
    await addGym.continueButtonTapped()
    #expect(coordinator.path.last?.equipment?.gym.equipment == GymTemplate.outdoors.equipment)
  }

  @Test func editingUpdatesTheListAndReturns() async throws {
    let coordinator = await loadedCoordinator(gyms: [box])
    coordinator.root.editGymTapped(box.id)
    coordinator.root.editGymTapped(box.id)
    #expect(coordinator.path.count == 1)
    let edit = try #require(coordinator.path.last?.editGym)
    edit.name = "Renamed"
    await edit.saveButtonTapped()

    #expect(coordinator.path.isEmpty)
    #expect(coordinator.root.activeGym?.name == "Renamed")
  }

  @Test func deletingRemovesTheGymAndReturns() async throws {
    let coordinator = await loadedCoordinator(gyms: [box])
    coordinator.root.editGymTapped(box.id)
    let edit = try #require(coordinator.path.last?.editGym)
    edit.deleteButtonTapped()
    await edit.alertButtonTapped(.confirmDelete)

    #expect(coordinator.path.isEmpty)
    #expect(coordinator.root.gyms.isEmpty)
  }
}
