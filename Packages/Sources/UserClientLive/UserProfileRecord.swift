import Foundation
import GRDB
import LocalDatabase
import Models

/// Row of `userProfile`. Never leaves this target; features get `UserProfile`.
struct UserProfileRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.userProfile
  /// Text UUIDs: readable, and the same form Postgres uses when rows sync.
  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var id: UUID
  var displayName: String?
  var unitSystem: String
  var homeGymID: UUID?
  var createdAt: Date
  var updatedAt: Date
  var deletedAt: Date?
  var syncState: SyncState

  enum Columns {
    static let createdAt = Column("createdAt")
    static let deletedAt = Column("deletedAt")
  }

  /// The local user: the oldest profile that was not deleted.
  static func current(_ db: Database) throws -> UserProfileRecord? {
    try UserProfileRecord
      .filter(Columns.deletedAt == nil)
      .order(Columns.createdAt)
      .fetchOne(db)
  }
}

extension UserProfileRecord {
  init(_ profile: UserProfile, syncState: SyncState = .pending) {
    self.init(
      id: profile.id.rawValue,
      displayName: profile.displayName,
      unitSystem: profile.unitSystem.rawValue,
      homeGymID: profile.homeGymID?.rawValue,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
      deletedAt: nil,
      syncState: syncState
    )
  }
}

extension UserProfile {
  init(_ record: UserProfileRecord) {
    self.init(
      id: ID(record.id),
      displayName: record.displayName,
      // Unknown values (a newer build wrote them, then the user downgraded) fall back instead of failing.
      unitSystem: UnitSystem(rawValue: record.unitSystem) ?? .metric,
      homeGymID: record.homeGymID.map { Gym.ID(rawValue: $0) },
      createdAt: record.createdAt,
      updatedAt: record.updatedAt
    )
  }
}
