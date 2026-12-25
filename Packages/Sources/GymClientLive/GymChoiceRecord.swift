import Foundation
import GRDB
import LocalDatabase

/// Row of `gymChoice`: when the user last chose to train at a gym.
struct GymChoiceRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.gymChoice

  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var gymID: UUID
  var chosenAt: Date

  enum Columns {
    static let chosenAt = Column("chosenAt")
  }
}
