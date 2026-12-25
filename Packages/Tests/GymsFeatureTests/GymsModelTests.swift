import CasePaths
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
struct GymsModelTests {
  let box = Gym.mock(id: UUID(101), name: "Box")
  let hotel = Gym.mock(id: UUID(102), name: "Hotel")
  let chosen = LockIsolated<Gym.ID?>(nil)
  let user: LockIsolated<UserProfile>

  init() {
    user = LockIsolated(.mock(homeGymID: Gym.ID(UUID(101))))
  }

  private func model(
    gyms: [Gym],
    updateUser: (@Sendable (UserProfile) async throws -> UserProfile)? = nil
  ) -> GymsModel {
    withDependencies { [user, chosen] in
      $0.gymClient.fetchGyms = { gyms }
      $0.gymClient.chooseGym = { chosen.setValue($0) }
      $0.userClient.fetchUser = { user.value }
      $0.userClient.updateUser = updateUser ?? { user.setValue($0); return $0 }
      $0.logger.log = { _ in }
    } operation: {
      GymsModel()
    }
  }

  @Test func splitsActiveAndOtherGyms() async {
    let model = model(gyms: [box, hotel])
    #expect(model.loadState == .loading)
    await model.task()
    #expect(model.loadState == .loaded)
    #expect(model.activeGym == box)
    #expect(model.otherGyms == [hotel])
  }

  @Test func deletedHomeGymMeansNoActiveGym() async {
    let model = model(gyms: [hotel])
    await model.task()
    #expect(model.activeGym == nil)
    #expect(model.otherGyms == [hotel])
  }

  @Test func loadFailureCanBeRetried() async {
    let shouldFail = LockIsolated(true)
    let model = withDependencies { [box] in
      $0.gymClient.fetchGyms = {
        if shouldFail.value { throw DiskFull() }
        return [box]
      }
      $0.userClient.fetchUser = { nil }
      $0.logger.log = { _ in }
    } operation: {
      GymsModel()
    }
    await model.task()
    #expect(model.loadState == .failed)

    shouldFail.setValue(false)
    await model.retryButtonTapped()
    #expect(model.loadState == .loaded)

    // A failed refresh keeps what is already shown.
    shouldFail.setValue(true)
    await model.task()
    #expect(model.loadState == .loaded)
    #expect(model.gyms == [box])
  }

  @Test func trainHereInTheSheetChangesPlanAndTodayGymAndClosesIt() async throws {
    let model = model(gyms: [box, hotel])
    await model.task()
    model.gymTapped(hotel.id)
    let details = try #require(model.destination?.details)
    #expect(!details.isActive)

    await details.trainHereButtonTapped()

    #expect(user.value.homeGymID == hotel.id)
    #expect(chosen.value == hotel.id)
    #expect(model.activeGym == hotel)
    #expect(model.destination == nil)
  }

  @Test func failedTrainHereKeepsTheSheetOpen() async throws {
    let model = model(gyms: [box, hotel]) { _ in throw DiskFull() }
    await model.task()
    model.gymTapped(hotel.id)
    let details = try #require(model.destination?.details)

    await details.trainHereButtonTapped()

    #expect(details.alert != nil)
    #expect(model.destination?.details === details)
    #expect(model.activeGym == box)
  }

  @Test func activeGymSheetDoesNotOfferTrainHere() async throws {
    let model = model(gyms: [box, hotel])
    await model.task()
    model.gymTapped(box.id)
    let details = try #require(model.destination?.details)
    #expect(details.isActive)
    await details.trainHereButtonTapped()
    #expect(chosen.value == nil)
  }

  @Test func editInTheSheetClosesItAndAsksToEdit() async throws {
    let model = model(gyms: [box, hotel])
    let edited = LockIsolated<[Gym]>([])
    model.onEditGym = { gym, isActive in
      #expect(!isActive)
      edited.withValue { $0.append(gym) }
    }
    await model.task()
    model.gymTapped(hotel.id)
    try #require(model.destination?.details).editButtonTapped()

    #expect(model.destination == nil)
    #expect(edited.value == [hotel])
  }

  @Test func contextMenuTrainHereCanBeRetried() async {
    let shouldFail = LockIsolated(true)
    let model = model(gyms: [box, hotel]) {
      if shouldFail.value { throw DiskFull() }
      return $0
    }
    await model.task()

    await model.trainHereTapped(hotel.id)
    #expect(model.destination?.alert != nil)
    #expect(model.activeGym == box)

    shouldFail.setValue(false)
    await model.alertButtonTapped(.retryTrainHere(hotel.id))
    #expect(model.destination == nil)
    #expect(model.activeGym == hotel)
  }

  @Test func onlyTheFirstGymBecomesActiveByItself() async {
    let model = model(gyms: [])
    await model.task()
    #expect(await model.gymAdded(box))
    #expect(user.value.homeGymID == box.id)
    #expect(await model.gymAdded(hotel) == false)
    #expect(model.activeGym == box)
    #expect(model.gyms == [box, hotel])
  }

  /// Before the list is loaded, an empty list does not mean "no gyms".
  @Test func gymAddedBeforeLoadingDoesNotBecomeActive() async {
    let model = model(gyms: [box])
    #expect(await model.gymAdded(hotel) == false)
    #expect(chosen.value == nil)
  }

  @Test func deletingTheActiveGymLeavesNoActiveGym() async {
    let model = model(gyms: [box, hotel])
    await model.task()
    model.gymDeleted(box.id)
    #expect(model.activeGym == nil)
    #expect(model.gyms == [hotel])
  }
}
