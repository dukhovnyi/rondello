import Foundation
import GRDB
import LocalDatabase
import Models

/// Row of `gym`. Equipment lives in `gymEquipment`.
struct GymRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.gym

  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var id: UUID
  var name: String
  var template: String
  var createdAt: Date
  var updatedAt: Date
  var deletedAt: Date?
  var syncState: SyncState

  enum Columns {
    static let createdAt = Column("createdAt")
    static let deletedAt = Column("deletedAt")
  }
}

extension GymRecord {
  init(_ gym: Gym) {
    self.init(
      id: gym.id.rawValue,
      name: gym.name,
      template: gym.template.rawValue,
      createdAt: gym.createdAt,
      updatedAt: gym.updatedAt,
      deletedAt: nil,
      syncState: .pending
    )
  }
}
