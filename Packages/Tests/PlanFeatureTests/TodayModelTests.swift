import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import LoggerClient
import Models
import PlanClient
import PlanFeature
import TestSupport
import Testing
import UserClient

@MainActor
@Suite(.dependencies {
  $0.date.now = .mockNow
  $0.uuid = .incrementing
  $0.calendar = .utc
  $0.planClient.nextSession = { _, _ in .mock }
  $0.planClient.latestWorkout = { nil }
})
struct TodayModelTests {
  let box = Gym.mock(id: UUID(1), name: "Box")
  let hotel = Gym.mock(id: UUID(2), name: "Hotel")
  let garage = Gym.mock(id: UUID(3), name: "Garage")

  private func model(lastChosen: Gym.ID?, home: Gym.ID?) -> TodayModel {
    let gyms = [box, hotel, garage]
    return withDependencies {
      $0.userClient.fetchUser = { .mock(homeGymID: home) }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.gymClient.lastChosenGymID = { lastChosen }
      $0.gymClient.fetchGym = { id in gyms.first { $0.id == id } }
      $0.gymClient.fetchGyms = { gyms }
    } operation: {
      TodayModel()
    }
  }

  @Test func startsAtTheGymOfThePreviousTraining() async {
    let model = model(lastChosen: hotel.id, home: garage.id)
    #expect(!model.isLoaded)
    await model.refresh()
    #expect(model.gym == hotel)
    #expect(model.isLoaded)
  }

  @Test func withoutPreviousTrainingUsesThePlannedGym() async {
    let model = model(lastChosen: nil, home: garage.id)
    await model.refresh()
    #expect(model.gym == garage)
  }

  @Test func missingGymsFallBackToTheFirstOne() async {
    let model = model(lastChosen: Gym.ID(UUID(98)), home: Gym.ID(UUID(99)))
    await model.refresh()
    #expect(model.gym == box)
  }

  @Test func refreshMovesTheDateForward() async {
    let model = model(lastChosen: nil, home: nil)
    #expect(model.date == nil)
    await model.refresh()
    #expect(model.date == .mockNow)

    let tomorrow = Date.mockNow.addingTimeInterval(86_400)
    await withDependencies { $0.date.now = tomorrow } operation: {
      await model.refresh()
    }
    #expect(model.date == tomorrow)
  }

  @Test func loadFailureIsLoggedAndIsNotShownAsNoGym() async {
    struct DiskFull: Error {}
    let logs = LockIsolated<[LogEntry]>([])
    let model = withDependencies {
      $0.userClient.fetchUser = { throw DiskFull() }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      TodayModel()
    }
    await model.refresh()
    #expect(model.date == .mockNow)
    #expect(model.content == .failed)
    #expect(logs.value.map(\.category) == [.persistence])
  }

  @Test func gymButtonPassesCurrentAndPlannedGym() async {
    let model = model(lastChosen: hotel.id, home: garage.id)
    let request = LockIsolated<[Gym.ID?]>([])
    model.onChooseGym = { selected, planned in request.setValue([selected, planned]) }
    await model.refresh()
    model.gymButtonTapped()
    #expect(request.value == [hotel.id, garage.id])
  }

  @Test func profileButtonAsksForProfile() {
    let model = TodayModel()
    let asked = LockIsolated(false)
    model.onProfile = { asked.setValue(true) }
    model.profileButtonTapped()
    #expect(asked.value)
  }

  // MARK: First run

  @Test func withoutGymsShowsTheNoGymState() async {
    let model = emptyModel()
    #expect(model.content == .loading)
    await model.refresh()
    #expect(model.content == .noGym(.mock))
  }

  @Test func withAGymAndNoWorkoutIsReadyToStart() async {
    let model = model(lastChosen: nil, home: garage.id)
    await model.refresh()
    #expect(model.content == .ready(.mock, previous: nil))
  }

  @Test func retryAfterFailureLoads() async {
    struct DiskFull: Error {}
    let fails = LockIsolated(true)
    let model = emptyModel {
      $0.userClient.fetchTrainingProfile = {
        if fails.value { throw DiskFull() }
        return .mock
      }
      $0.logger.log = { _ in }
    }
    await model.refresh()
    #expect(model.content == .failed)
    fails.setValue(false)
    await model.retryButtonTapped()
    #expect(model.content == .noGym(.mock))
  }

  @Test func failedRefreshKeepsWhatIsOnScreen() async {
    struct DiskFull: Error {}
    let fails = LockIsolated(false)
    let model = emptyModel {
      $0.userClient.fetchTrainingProfile = {
        if fails.value { throw DiskFull() }
        return .mock
      }
      $0.logger.log = { _ in }
    }
    await model.refresh()
    fails.setValue(true)
    await model.refresh()
    #expect(model.content == .noGym(.mock))
  }

  @Test func withoutAGymBothButtonsAskToAddOne() async {
    let model = emptyModel()
    let asked = LockIsolated(0)
    model.onAddGym = { asked.withValue { $0 += 1 } }
    await model.refresh()
    model.gymButtonTapped()
    model.addGymButtonTapped()
    #expect(asked.value == 2)
  }

  @Test func trainingWithoutAGymSavesOneWithOnlyRunningAndMakesItHome() async {
    let savedGym = LockIsolated<Gym?>(nil)
    let savedUser = LockIsolated<UserProfile?>(nil)
    let model = emptyModel {
      $0.gymClient.saveGym = { gym in
        savedGym.setValue(gym)
        return gym
      }
      $0.userClient.updateUser = { user in
        savedUser.setValue(user)
        return user
      }
    }
    await model.refresh()
    await model.withoutGymButtonTapped()

    let expected = Gym.bodyweightAndRunning(id: Gym.ID(UUID(0)), now: .mockNow)
    #expect(expected.equipment == [.runningRoute])
    #expect(savedGym.value == expected)
    #expect(savedUser.value?.homeGymID == expected.id)
    #expect(model.content == .ready(.mock, previous: nil))
  }

  @Test func failedNoGymChoiceShowsAlertAndRetrySaves() async {
    struct DiskFull: Error {}
    let attempts = LockIsolated(0)
    let model = emptyModel {
      $0.gymClient.saveGym = { gym in
        attempts.withValue { $0 += 1 }
        if attempts.value == 1 { throw DiskFull() }
        return gym
      }
      $0.userClient.updateUser = { $0 }
      $0.logger.log = { _ in }
    }
    await model.refresh()
    await model.withoutGymButtonTapped()
    #expect(model.alert == .withoutGymFailed)
    #expect(model.content == .noGym(.mock))

    await model.alertButtonTapped(.retryWithoutGym)
    #expect(model.alert == nil)
    #expect(model.gym != nil)
  }

  @Test func choosingAGymShowsWhatIsNextThere() async {
    let asked = LockIsolated<[Gym.ID]>([])
    let model = model(lastChosen: nil, home: nil)
    await withDependencies {
      $0.planClient.nextSession = { _, gym in
        asked.withValue { $0.append(gym.id) }
        return .mock
      }
    } operation: {
      await model.gymChosen(box)
      await model.gymChosen(hotel)
    }
    #expect(model.gym == hotel)
    #expect(asked.value == [box.id, hotel.id])
  }

  @Test func homeGymFailureStillShowsTheNewGym() async {
    struct DiskFull: Error {}
    let logs = LockIsolated<[LogEntry]>([])
    let model = emptyModel {
      $0.userClient.updateUser = { _ in throw DiskFull() }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    }
    await model.refresh()
    await model.gymAdded(box)
    #expect(model.content == .ready(.mock, previous: nil))
    #expect(logs.value.count == 1)
  }

  @Test func baselineButtonPassesTheProfileAndShowsTheSavedOne() async {
    var untested = TrainingProfile.mock
    untested.baseline = .notTested
    let model = emptyModel { [untested] in $0.userClient.fetchTrainingProfile = { untested } }
    let passed = LockIsolated<TrainingProfile?>(nil)
    model.onBaselineTests = { passed.setValue($0) }
    await model.refresh()
    model.baselineTestsButtonTapped()
    #expect(passed.value == untested)
    model.trainingProfileSaved(.mock)
    #expect(model.content == .noGym(.mock))
  }

  private func emptyModel(_ override: (inout DependencyValues) -> Void = { _ in }) -> TodayModel {
    withDependencies {
      $0.userClient.fetchUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.gymClient.lastChosenGymID = { nil }
      $0.gymClient.fetchGyms = { [] }
      override(&$0)
    } operation: {
      TodayModel()
    }
  }
}
