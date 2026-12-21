import Dependencies
import Foundation
import GRDB
import LocalDatabase
import Models
import UserClient

extension UserClient: DependencyKey {
  public static var liveValue: UserClient {
    @Dependency(\.appDatabase) var database
    return .live(database: database)
  }

  /// Backed by `database`. Ids and timestamps come from `\.uuid` and `\.date` at call time.
  public static func live(database: AppDatabase) -> UserClient {
    UserClient(
      ensureUser: {
        @Dependency(\.uuid) var uuid
        @Dependency(\.date.now) var now
        let newUser = UserProfile(id: UserProfile.ID(uuid()), createdAt: now, updatedAt: now)
        return try await database.write { db in
          if let existing = try UserProfileRecord.current(db) {
            return UserProfile(existing)
          }
          try UserProfileRecord(newUser).insert(db)
          try OnboardingProgressRecord(userID: newUser.id.rawValue, progress: .notStarted, updatedAt: now)
            .insert(db)
          return newUser
        }
      },
      fetchUser: {
        try await database.read { db in
          try UserProfileRecord.current(db).map(UserProfile.init)
        }
      },
      updateUser: { profile in
        @Dependency(\.date.now) var now
        return try await database.write { db in
          guard var record = try UserProfileRecord.fetchOne(db, key: profile.id.rawValue),
                record.deletedAt == nil
          else { throw UserClientError.userNotFound }
          record.displayName = profile.displayName
          record.unitSystem = profile.unitSystem.rawValue
          record.homeGymID = profile.homeGymID?.rawValue
          record.updatedAt = now
          record.syncState = .pending
          try record.update(db)
          return UserProfile(record)
        }
      },
      observeUser: {
        database.observe { db in
          try UserProfileRecord.current(db).map(UserProfile.init)
        }
      },
      fetchTrainingProfile: {
        try await database.read { db in
          guard let user = try UserProfileRecord.current(db) else { return .empty }
          return try TrainingProfileRecord.fetchOne(db, key: user.id).map(TrainingProfile.init) ?? .empty
        }
      },
      saveTrainingProfile: { profile in
        @Dependency(\.date.now) var now
        try await database.write { db in
          guard let user = try UserProfileRecord.current(db) else { throw UserClientError.userNotFound }
          try TrainingProfileRecord(userID: user.id, profile: profile, updatedAt: now).upsert(db)
        }
      },
      onboardingProgress: {
        try await database.read { db in
          try OnboardingProgress(currentProgressRecord(db))
        }
      },
      completeOnboardingStep: { step in
        @Dependency(\.date.now) var now
        return try await database.write { db in
          var record = try currentProgressRecord(db)
          var progress = OnboardingProgress(record)
          progress.completedSteps.insert(step)
          record = OnboardingProgressRecord(userID: record.userID, progress: progress, updatedAt: now)
          try record.update(db)
          return progress
        }
      },
      completeOnboarding: {
        @Dependency(\.date.now) var now
        return try await database.write { db in
          var record = try currentProgressRecord(db)
          var progress = OnboardingProgress(record)
          guard !progress.isCompleted else { return progress }
          progress.completedAt = now
          record = OnboardingProgressRecord(userID: record.userID, progress: progress, updatedAt: now)
          try record.update(db)
          return progress
        }
      }
    )
  }
}

/// Onboarding row of the local user; throws `userNotFound` before `ensureUser()`.
private func currentProgressRecord(_ db: Database) throws -> OnboardingProgressRecord {
  guard let user = try UserProfileRecord.current(db) else { throw UserClientError.userNotFound }
  if let record = try OnboardingProgressRecord.fetchOne(db, key: user.id) {
    return record
  }
  // Self-heal: a user row without onboarding row should not exist, but never block the user on it.
  let record = OnboardingProgressRecord(userID: user.id, progress: .notStarted, updatedAt: user.createdAt)
  try record.insert(db)
  return record
}
