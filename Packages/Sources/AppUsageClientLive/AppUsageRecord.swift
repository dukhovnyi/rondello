import Foundation
import GRDB
import LocalDatabase
import Models

/// The single row (id 1) of `appUsage`.
struct AppUsageRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.appUsage
  static let singletonID = 1

  var id: Int = Self.singletonID
  var firstLaunchAt: Date
  var lastLaunchAt: Date
  var lastActiveAt: Date
  var launchCount: Int
  var appVersion: String
  var previousAppVersion: String?

  static func fetch(_ db: Database) throws -> AppUsageRecord? {
    try fetchOne(db, key: singletonID)
  }
}

extension AppUsage {
  init(_ record: AppUsageRecord) {
    self.init(
      firstLaunchAt: record.firstLaunchAt,
      lastLaunchAt: record.lastLaunchAt,
      lastActiveAt: record.lastActiveAt,
      launchCount: record.launchCount,
      appVersion: record.appVersion,
      previousAppVersion: record.previousAppVersion
    )
  }
}
