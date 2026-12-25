import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import GRDB
import LocalDatabase
import Models
import TestSupport
import Testing
import UserClient
import UserClientLive

@Suite(.dependencies {
  $0.date.now = .mockNow
  $0.uuid = .incrementing
})
struct UserClientLiveTests {
  let database = AppDatabase.inMemory()
  var client: UserClient { .live(database: database) }

  @Test func noUserBeforeEnsure() async throws {
    #expect(try await client.fetchUser() == nil)
  }

  @Test func ensureUserCreatesLocalUserOnce() async throws {
    let first = try await client.ensureUser()
    let second = try await client.ensureUser()

    expectNoDifference(first, .mock(displayName: nil))
    #expect(second == first)
    #expect(try await client.fetchUser() == first)
  }

  @Test func idsAreStoredAsLowercaseText() async throws {
    let user = try await client.ensureUser()
    let stored = try await database.read { db in
      try [
        String.fetchOne(db, sql: "SELECT id FROM userProfile"),
        String.fetchOne(db, sql: "SELECT userID FROM onboardingProgress"),
        String.fetchOne(db, sql: "SELECT typeof(id) FROM userProfile"),
      ]
    }
    let expected = user.id.rawValue.uuidString.lowercased()
    #expect(stored == [expected, expected, "text"])
  }

  @Test func newUserStartsOnboardingFromScratch() async throws {
    _ = try await client.ensureUser()
    #expect(try await client.onboardingProgress() == .notStarted)
  }

  @Test func updateUserPersistsEditableFieldsAndBumpsUpdatedAt() async throws {
    var user = try await client.ensureUser()
    let later = Date.mockNow.addingTimeInterval(60)
    user.displayName = "Sam"
    user.unitSystem = .imperial
    user.homeGymID = Gym.ID(UUID(7))

    let saved = try await withDependencies { $0.date.now = later } operation: {
      try await client.updateUser(user)
    }

    var expected = user
    expected.updatedAt = later
    let fetched = try await client.fetchUser()
    expectNoDifference(saved, expected)
    expectNoDifference(fetched, expected)
  }

  @Test func updateUnknownUserThrows() async throws {
    await #expect(throws: UserClientError.userNotFound) {
      try await client.updateUser(.mock(id: UUID(99)))
    }
  }

  @Test func onboardingWithoutUserThrows() async throws {
    await #expect(throws: UserClientError.userNotFound) {
      try await client.completeOnboardingStep(.goal)
    }
  }

  @Test func onboardingStepsAccumulateAndResume() async throws {
    _ = try await client.ensureUser()
    _ = try await client.completeOnboardingStep(.goal)
    _ = try await client.completeOnboardingStep(.startingPoint)
    _ = try await client.completeOnboardingStep(.goal)

    let progress = try await client.onboardingProgress()
    #expect(progress.completedSteps == [.goal, .startingPoint])
    #expect(progress.nextStep == .schedule)
  }

  @Test func completingOnboardingIsStoredAndIdempotent() async throws {
    _ = try await client.ensureUser()
    let completed = try await client.completeOnboarding()
    let again = try await withDependencies {
      $0.date.now = Date.mockNow.addingTimeInterval(3_600)
    } operation: {
      try await client.completeOnboarding()
    }

    #expect(completed.completedAt == .mockNow)
    #expect(again.completedAt == .mockNow)
    #expect(try await client.onboardingProgress().isCompleted)
  }

  @Test func trainingProfileIsEmptyBeforeFirstSave() async throws {
    _ = try await client.ensureUser()
    #expect(try await client.fetchTrainingProfile() == .empty)
  }

  @Test func trainingProfileRoundTrips() async throws {
    _ = try await client.ensureUser()
    try await client.saveTrainingProfile(.mock)
    let fetched = try await client.fetchTrainingProfile()
    expectNoDifference(fetched, .mock)
  }

  @Test func overheadOnlyShoulderRoundTrips() async throws {
    _ = try await client.ensureUser()
    let limits = Limitations(areas: [.shoulder], shoulderOverheadOnly: true)
    try await client.saveTrainingProfile(TrainingProfile(limitations: limits))
    #expect(try await client.fetchTrainingProfile().limitations == limits)
  }

  @Test func savingTrainingProfileTwiceKeepsLatest() async throws {
    _ = try await client.ensureUser()
    try await client.saveTrainingProfile(TrainingProfile(goal: .fitnessRacing))
    try await client.saveTrainingProfile(.mock)
    #expect(try await client.fetchTrainingProfile() == .mock)
  }

  @Test func savingTrainingProfileWithoutUserThrows() async throws {
    await #expect(throws: UserClientError.userNotFound) {
      try await client.saveTrainingProfile(.mock)
    }
  }

  @Test func observeUserEmitsCurrentThenChanges() async throws {
    var iterator = client.observeUser().makeAsyncIterator()
    #expect(try await iterator.next() == .some(nil))

    let user = try await client.ensureUser()
    #expect(try await iterator.next() == .some(user))
  }
}
