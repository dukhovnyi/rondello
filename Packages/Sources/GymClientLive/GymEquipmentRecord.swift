import Foundation
import GRDB
import LocalDatabase

/// Row of `gymEquipment`: one item one gym has.
struct GymEquipmentRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.gymEquipment

  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var gymID: UUID
  var equipment: String

  enum Columns {
    static let gymID = Column("gymID")
  }
}
