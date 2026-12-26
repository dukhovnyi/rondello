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
        try [
          AppDatabase.Table.userProfile, AppDatabase.Table.onboardingProgress, AppDatabase.Table.appUsage,
          AppDatabase.Table.trainingProfile, AppDatabase.Table.gym, AppDatabase.Table.gymEquipment,
          AppDatabase.Table.gymChoice, AppDatabase.Table.workout,
        ]
          .map { try db.tableExists($0) }
      )
    }
    #expect(migrated)
    #expect(tables == Array(repeating: true, count: 8))
  }

  @Test(arguments: [AppDatabase.Table.userProfile, AppDatabase.Table.gym, AppDatabase.Table.workout])
  func syncedTablesCarrySyncColumns(table: String) throws {
    let writer = try AppDatabase.inMemory().writer()
    let columns = try writer.read { db in
      try db.columns(in: table).map(\.name)
    }
    for required in ["id", "updatedAt", "deletedAt", "syncState"] {
      #expect(columns.contains(required), "missing \(required)")
    }
  }

  @Test func v2KeepsEveryV1Row() throws {
    let writer = try DatabaseQueue()
    try AppDatabase.migrator.migrate(writer, upTo: AppDatabase.Migration.v1_user)
    try writer.write { db in
      try db.execute(sql: """
        INSERT INTO userProfile (id, displayName, unitSystem, createdAt, updatedAt) VALUES ('u1', 'Alex', 'metric', 0, 0);
        INSERT INTO onboardingProgress (userID, completedSteps, updatedAt) VALUES ('u1', '["goal"]', 0);
        INSERT INTO appUsage (id, firstLaunchAt, lastLaunchAt, lastActiveAt, launchCount, appVersion)
          VALUES (1, 0, 0, 0, 3, '1.0');
        """)
    }

    try AppDatabase.migrator.migrate(writer)

    let rows = try writer.read { db in
      try [
        String.fetchOne(db, sql: "SELECT displayName FROM userProfile WHERE id = 'u1'"),
        String.fetchOne(db, sql: "SELECT completedSteps FROM onboardingProgress WHERE userID = 'u1'"),
        String.fetchOne(db, sql: "SELECT launchCount FROM appUsage"),
      ]
    }
    #expect(rows == ["Alex", #"["goal"]"#, "3"])
  }

  @Test func v3KeepsEveryV2Row() throws {
    let writer = try DatabaseQueue()
    try AppDatabase.migrator.migrate(writer, upTo: AppDatabase.Migration.v2_trainingProfileAndGyms)
    try writer.write { db in
      try db.execute(sql: """
        INSERT INTO userProfile (id, unitSystem, homeGymID, createdAt, updatedAt) VALUES ('u1', 'metric', 'g1', 0, 0);
        INSERT INTO trainingProfile (userID, goal, daysPerWeek, sessionMinutes, updatedAt) VALUES ('u1', 'hybrid', 3, 60, 0);
        INSERT INTO gym (id, name, template, createdAt, updatedAt) VALUES ('g1', 'Box', 'raceReady', 0, 0);
        INSERT INTO gymEquipment (gymID, equipment) VALUES ('g1', 'rower');
        """)
    }

    try AppDatabase.migrator.migrate(writer)

    let rows = try writer.read { db in
      try [
        String.fetchOne(db, sql: "SELECT homeGymID FROM userProfile"),
        String.fetchOne(db, sql: "SELECT goal FROM trainingProfile"),
        String.fetchOne(db, sql: "SELECT name FROM gym"),
        String.fetchOne(db, sql: "SELECT equipment FROM gymEquipment"),
      ]
    }
    #expect(rows == ["g1", "hybrid", "Box", "rower"])
  }

  @Test func v4KeepsEveryV3Row() throws {
    let writer = try DatabaseQueue()
    try AppDatabase.migrator.migrate(writer, upTo: AppDatabase.Migration.v3_gymChoice)
    try writer.write { db in
      try db.execute(sql: """
        INSERT INTO gym (id, name, template, createdAt, updatedAt) VALUES ('g1', 'Box', 'raceReady', 0, 0);
        INSERT INTO gymEquipment (gymID, equipment) VALUES ('g1', 'rower');
        INSERT INTO gymChoice (gymID, chosenAt) VALUES ('g1', 0);
        """)
    }

    try AppDatabase.migrator.migrate(writer)

    let rows = try writer.read { db in
      try [
        String.fetchOne(db, sql: "SELECT name FROM gym"),
        String.fetchOne(db, sql: "SELECT equipment FROM gymEquipment"),
        String.fetchOne(db, sql: "SELECT gymID FROM gymChoice"),
      ]
    }
    #expect(rows == ["Box", "rower", "g1"])
  }

  @Test func v5KeepsProfilesWithTheStricterShoulderAnswer() throws {
    let writer = try DatabaseQueue()
    try AppDatabase.migrator.migrate(writer, upTo: AppDatabase.Migration.v4_workout)
    try writer.write { db in
      try db.execute(sql: """
        INSERT INTO userProfile (id, unitSystem, createdAt, updatedAt) VALUES ('u1', 'metric', 0, 0);
        INSERT INTO trainingProfile (userID, daysPerWeek, sessionMinutes, limitationAreas, updatedAt)
          VALUES ('u1', 3, 60, '["shoulder"]', 0);
        INSERT INTO workout (id, startedAt, activity, checkIn, updatedAt) VALUES ('w1', 0, '{}', '{}', 0);
        """)
    }

    try AppDatabase.migrator.migrate(writer)

    let rows = try writer.read { db in
      try [
        String.fetchOne(db, sql: "SELECT limitationAreas FROM trainingProfile"),
        String.fetchOne(db, sql: "SELECT shoulderOverheadOnly FROM trainingProfile"),
        String.fetchOne(db, sql: "SELECT id FROM workout"),
      ]
    }
    #expect(rows == [#"["shoulder"]"#, "0", "w1"])
  }

  @Test func v6KeepsWorkoutsWithoutMarks() throws {
    let writer = try DatabaseQueue()
    try AppDatabase.migrator.migrate(writer, upTo: AppDatabase.Migration.v5_shoulderLimit)
    try writer.write { db in
      try db.execute(sql: """
        INSERT INTO workout (id, startedAt, activity, checkIn, note, updatedAt)
          VALUES ('w1', 0, '{"a":1}', '{}', 'Good', 0);
        """)
    }

    try AppDatabase.migrator.migrate(writer)

    let rows = try writer.read { db in
      try [
        String.fetchOne(db, sql: "SELECT activity FROM workout WHERE id = 'w1'"),
        String.fetchOne(db, sql: "SELECT note FROM workout"),
        String.fetchOne(db, sql: "SELECT progress FROM workout"),
      ]
    }
    #expect(rows == [#"{"a":1}"#, "Good", "{}"])
  }

  @Test func deletingGymDeletesItsEquipment() throws {
    let writer = try AppDatabase.inMemory().writer()
    let remaining = try writer.write { db in
      try db.execute(sql: """
        INSERT INTO gym (id, name, template, createdAt, updatedAt) VALUES ('g1', 'Box', 'empty', 0, 0);
        INSERT INTO gymEquipment (gymID, equipment) VALUES ('g1', 'rower');
        DELETE FROM gym WHERE id = 'g1';
        """)
      return try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM gymEquipment")
    }
    #expect(remaining == 0)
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
