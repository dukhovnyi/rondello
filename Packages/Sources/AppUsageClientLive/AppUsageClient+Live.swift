import AppUsageClient
import Dependencies
import Foundation
import GRDB
import LocalDatabase
import Models

extension AppUsageClient: DependencyKey {
  public static var liveValue: AppUsageClient {
    @Dependency(\.appDatabase) var database
    return .live(database: database)
  }

  public static func live(database: AppDatabase) -> AppUsageClient {
    AppUsageClient(
      recordLaunch: { appVersion in
        @Dependency(\.date.now) var now
        return try await database.write { db in
          guard var record = try AppUsageRecord.fetch(db) else {
            let record = AppUsageRecord(
              firstLaunchAt: now,
              lastLaunchAt: now,
              lastActiveAt: now,
              launchCount: 1,
              appVersion: appVersion
            )
            try record.insert(db)
            return AppUsage(record)
          }
          record.previousAppVersion = record.appVersion
          record.appVersion = appVersion
          record.launchCount += 1
          record.lastLaunchAt = now
          record.lastActiveAt = now
          try record.update(db)
          return AppUsage(record)
        }
      },
      recordActivity: {
        @Dependency(\.date.now) var now
        try await database.write { db in
          guard var record = try AppUsageRecord.fetch(db) else { return }
          record.lastActiveAt = now
          try record.update(db)
        }
      },
      fetch: {
        try await database.read { db in
          try AppUsageRecord.fetch(db).map(AppUsage.init)
        }
      }
    )
  }
}
