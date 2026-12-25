import Dependencies
import Foundation
import GRDB
import GymClient
import LocalDatabase
import Models

extension GymClient: DependencyKey {
  public static var liveValue: GymClient {
    @Dependency(\.appDatabase) var database
    return .live(database: database)
  }

  public static func live(database: AppDatabase) -> GymClient {
    GymClient(
      fetchGyms: {
        try await database.read { db in
          try GymRecord
            .filter(GymRecord.Columns.deletedAt == nil)
            .order(GymRecord.Columns.createdAt)
            .fetchAll(db)
            .map { try gym(from: $0, in: db) }
        }
      },
      fetchGym: { id in
        try await database.read { db in
          guard let record = try GymRecord.fetchOne(db, key: id.rawValue), record.deletedAt == nil else {
            return nil
          }
          return try gym(from: record, in: db)
        }
      },
      saveGym: { gym in
        @Dependency(\.date.now) var now
        var saved = gym
        saved.updatedAt = now
        return try await database.write { [saved] db in
          try GymRecord(saved).upsert(db)
          try GymEquipmentRecord
            .filter(GymEquipmentRecord.Columns.gymID == saved.id.rawValue.databaseText)
            .deleteAll(db)
          for item in saved.equipment.map(\.rawValue).sorted() {
            try GymEquipmentRecord(gymID: saved.id.rawValue, equipment: item).insert(db)
          }
          return saved
        }
      },
      deleteGym: { id in
        @Dependency(\.date.now) var now
        try await database.write { [now] db in
          guard var record = try GymRecord.fetchOne(db, key: id.rawValue.databaseText), record.deletedAt == nil
          else { return }
          record.deletedAt = now
          record.updatedAt = now
          record.syncState = .pending
          try record.update(db)
        }
      },
      chooseGym: { id in
        @Dependency(\.date.now) var now
        try await database.write { [now] db in
          try GymChoiceRecord(gymID: id.rawValue, chosenAt: now).upsert(db)
        }
      },
      lastChosenGymID: {
        try await database.read { db in
          let choices = try GymChoiceRecord.order(GymChoiceRecord.Columns.chosenAt.desc).fetchAll(db)
          return try choices.first { choice in
            guard let gym = try GymRecord.fetchOne(db, key: choice.gymID.databaseText) else { return false }
            return gym.deletedAt == nil
          }
          .map { Gym.ID($0.gymID) }
        }
      }
    )
  }
}

private func gym(from record: GymRecord, in db: Database) throws -> Gym {
  let equipment = try GymEquipmentRecord
    .filter(GymEquipmentRecord.Columns.gymID == record.id.databaseText)
    .fetchAll(db)
    // Items a newer build added and this build does not know are skipped, not an error.
    .compactMap { Equipment(rawValue: $0.equipment) }
  return Gym(
    id: Gym.ID(record.id),
    name: record.name,
    template: GymTemplate(rawValue: record.template) ?? .empty,
    equipment: Set(equipment),
    createdAt: record.createdAt,
    updatedAt: record.updatedAt
  )
}

extension UUID {
  /// Column filters encode a `UUID` as a 16-byte blob, but ids are stored as lowercase text
  /// (`databaseUUIDEncodingStrategy`), so compare against this instead.
  fileprivate var databaseText: String { uuidString.lowercased() }
}
