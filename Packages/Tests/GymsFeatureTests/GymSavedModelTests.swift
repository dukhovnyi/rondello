import Dependencies
import DependenciesTestSupport
import GymClient
import GymsFeature
import LoggerClient
import Models
import TestSupport
import Testing
import UserClient

@MainActor
struct GymSavedModelTests {
  @Test func trainHereMakesTheGymActiveThenFinishes() async {
    let events = LockIsolated<[String]>([])
    let model = withDependencies {
      $0.gymClient.chooseGym = { _ in }
      $0.userClient.fetchUser = { .mock }
      $0.userClient.updateUser = { user in
        #expect(user.homeGymID == Gym.mock().id)
        return user
      }
    } operation: {
      GymSavedModel(gym: .mock(), isActive: false)
    }
    model.onMadeActive = { events.withValue { $0.append("active") } }
    model.onDone = { events.withValue { $0.append("done") } }

    await model.trainHereButtonTapped()
    #expect(events.value == ["active", "done"])
  }

  @Test func laterOnlyFinishes() {
    let isDone = LockIsolated(false)
    let model = GymSavedModel(gym: .mock(), isActive: false)
    model.onDone = { isDone.setValue(true) }
    model.doneButtonTapped()
    #expect(isDone.value)
  }

  @Test func failureStaysOnTheScreen() async {
    let model = withDependencies {
      $0.gymClient.chooseGym = { _ in throw DiskFull() }
      $0.logger.log = { _ in }
    } operation: {
      GymSavedModel(gym: .mock(), isActive: false)
    }
    await model.trainHereButtonTapped()
    #expect(model.alert != nil)
    #expect(!model.isSaving)
  }
}
