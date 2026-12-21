import Foundation
import GRDB
import LocalDatabase
import Testing

struct MigrationTests {
  @Test func freshDatabaseHasAllMigrationsApplied() throws {
    let writer = try AppDatabase.inMemory().writer()
    let (migrated, tables) = try writer.read { db in
      (
        try AppDatabase.migrator.hasCompletedMigrations(db),
        try [AppDatabase.Table.userProfile, AppDatabase.Table.onboardingProgress, AppDatabase.Table.appUsage]
          .map { try db.tableExists($0) }
      )
    }
    #expect(migrated)
    #expect(tables == [true, true, true])
  }

  @Test func syncedTablesCarrySyncColumns() throws {
    let writer = try AppDatabase.inMemory().writer()
    let columns = try writer.read { db in
      try db.columns(in: AppDatabase.Table.userProfile).map(\.name)
    }
    for required in ["id", "updatedAt", "deletedAt", "syncState"] {
      #expect(columns.contains(required), "missing \(required)")
    }
  }

  @Test func onboardingRowRequiresExistingUser() throws {
    let writer = try AppDatabase.inMemory().writer()
    #expect(throws: DatabaseError.self) {
      try writer.write { db in
        try db.execute(
          sql: "INSERT INTO onboardingProgress (userID, updatedAt) VALUES (?, ?)",
          arguments: ["missing-user", Date(timeIntervalSince1970: 0)]
        )
      }
    }
  }

  @Test func appUsageAllowsOnlyOneRow() throws {
    let writer = try AppDatabase.inMemory().writer()
    #expect(throws: DatabaseError.self) {
      try writer.write { db in
        try db.execute(
          sql: """
            INSERT INTO appUsage (id, firstLaunchAt, lastLaunchAt, lastActiveAt, launchCount, appVersion)
            VALUES (2, 0, 0, 0, 1, '1.0')
            """
        )
      }
    }
  }

  /// The directory name has a space, like the real "Application Support".
  @Test func dataSurvivesReopeningTheFile() async throws {
    let directory = FileManager.default.temporaryDirectory
      .appending(path: "Application Support \(UUID().uuidString)", directoryHint: .isDirectory)
    defer { try? FileManager.default.removeItem(at: directory) }

    try await AppDatabase.onDisk(directory: { directory }).write { db in
      try db.execute(
        sql: """
          INSERT INTO userProfile (id, unitSystem, createdAt, updatedAt) VALUES ('u1', 'metric', 0, 0)
          """
      )
    }

    let count = try await AppDatabase.onDisk(directory: { directory }).read { db in
      try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM userProfile")
    }
    #expect(count == 1)
  }

  @Test func failedOpenIsRetriedOnNextUse() throws {
    struct DiskUnavailable: Error {}
    let attempts = LockIsolatedCounter()
    let database = AppDatabase {
      if attempts.increment() == 1 { throw DiskUnavailable() }
      return try DatabaseQueue()
    }
    #expect(throws: DiskUnavailable.self) { try database.writer() }
    _ = try database.writer()
    _ = try database.writer()
    #expect(attempts.value == 2)
  }
}

/// Minimal thread-safe counter so this test target needs no extra dependencies.
private final class LockIsolatedCounter: @unchecked Sendable {
  private let lock = NSLock()
  private var count = 0
  var value: Int { lock.withLock { count } }
  func increment() -> Int { lock.withLock { count += 1; return count } }
}
