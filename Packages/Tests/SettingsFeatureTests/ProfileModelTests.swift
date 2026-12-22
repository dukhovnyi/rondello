import CustomDump
import Dependencies
import DependenciesTestSupport
import LoggerClient
import Models
import SettingsFeature
import TestSupport
import Testing
import UserClient

@MainActor
struct ProfileModelTests {
  @Test func taskLoadsUserAndTrainingProfile() async {
    let model = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
    } operation: {
      ProfileModel()
    }
    #expect(model.state == .loading)

    await model.task()

    expectNoDifference(model.state, .loaded(.mock, .mock))
  }

  @Test func failureIsLoggedAndRetryRecovers() async {
    let shouldFail = LockIsolated(true)
    let logs = LockIsolated<[LogEntry]>([])
    let model = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = {
        if shouldFail.value { throw DiskFull() }
        return .mock
      }
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      ProfileModel()
    }

    await model.task()
    #expect(model.state == .failed)
    #expect(logs.value.map(\.category) == [.persistence])

    shouldFail.setValue(false)
    await model.retryButtonTapped()
    expectNoDifference(model.state, .loaded(.mock, .mock))
  }

  @Test(arguments: ProfileModel.Field.allCases)
  func rowTappedAsksToEditTheLoadedProfile(field: ProfileModel.Field) async {
    let requests = LockIsolated<[ProfileModel.Field]>([])
    let model = withDependencies {
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
    } operation: {
      ProfileModel()
    }
    model.onEdit = { field, profile in
      #expect(profile == .mock)
      requests.withValue { $0.append(field) }
    }

    model.rowTapped(field)
    #expect(requests.value.isEmpty)

    await model.task()
    model.rowTapped(field)
    #expect(requests.value == [field])
  }
}

private struct DiskFull: Error {}
