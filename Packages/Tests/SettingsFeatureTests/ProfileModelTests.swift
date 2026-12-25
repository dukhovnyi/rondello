import AppIconClient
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
      $0.appIconClient.current = { .light }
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
      $0.appIconClient.current = { .light }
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
      $0.appIconClient.current = { .light }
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

  @Test func choosingAnIconChangesItOnce() async {
    let changes = LockIsolated<[AppIcon]>([])
    let model = await profile { icon in changes.withValue { $0.append(icon) } }
    #expect(model.appIcon == .light)

    await model.appIconTapped(.light)
    #expect(changes.value.isEmpty)

    await model.appIconTapped(.dark)
    await model.appIconTapped(.dark)
    #expect(model.appIcon == .dark)
    #expect(changes.value == [.dark])
  }

  @Test func failedIconChangeKeepsTheOldIconAndCanBeRetried() async {
    let shouldFail = LockIsolated(true)
    let logs = LockIsolated<[LogEntry]>([])
    let model = await profile(logs: logs) { _ in
      if shouldFail.value { throw DiskFull() }
    }
    await model.appIconTapped(.dark)
    #expect(model.appIcon == .light)
    #expect(model.appIconChangeFailed)
    #expect(logs.value.map(\.category) == [.settings])

    shouldFail.setValue(false)
    await model.appIconTapped(.dark)
    #expect(model.appIcon == .dark)
    #expect(!model.appIconChangeFailed)
  }

  private func profile(
    logs: LockIsolated<[LogEntry]> = LockIsolated([]),
    setIcon: @escaping @Sendable (AppIcon) async throws -> Void
  ) async -> ProfileModel {
    let model = withDependencies {
      $0.appIconClient.current = { .light }
      $0.userClient.ensureUser = { .mock }
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.appIconClient.set = setIcon
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      ProfileModel()
    }
    await model.task()
    return model
  }
}

private struct DiskFull: Error {}
