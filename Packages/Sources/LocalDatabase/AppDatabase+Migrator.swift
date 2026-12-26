import GRDB

extension AppDatabase {
  /// Versioned schema history. Rules (see the `offline-first-persistence` skill):
  /// - Never edit or reorder a registered migration once it shipped; add a new one.
  /// - Migrations are additive. No `eraseDatabaseOnSchemaChange`, ever.
  /// - Every synced row has `id` (client UUID), `updatedAt`, `deletedAt`, `syncState`.
  /// - Each new migration gets a test in `LocalDatabaseTests` that migrates a database
  ///   holding rows from the previous version and checks nothing was lost.
  public static var migrator: DatabaseMigrator {
    var migrator = DatabaseMigrator()
    migrator.registerMigration(Migration.v1_user) { db in
      try db.create(table: Table.userProfile) { t in
        t.primaryKey("id", .text)
        t.column("displayName", .text)
        t.column("unitSystem", .text).notNull()
        t.column("homeGymID", .text)  // becomes a reference once the gym table exists
        t.column("createdAt", .datetime).notNull()
        t.column("updatedAt", .datetime).notNull()
        t.column("deletedAt", .datetime)
        t.column("syncState", .text).notNull().defaults(to: SyncState.pending.rawValue)
      }

      try db.create(table: Table.onboardingProgress) { t in
        t.primaryKey("userID", .text)
          .references(Table.userProfile, onDelete: .cascade)
        t.column("completedSteps", .jsonText).notNull().defaults(to: "[]")
        t.column("completedAt", .datetime)
        t.column("updatedAt", .datetime).notNull()
      }

      // Device-local, never synced: a single row with id 1.
      try db.create(table: Table.appUsage) { t in
        t.primaryKey("id", .integer).check { $0 == 1 }
        t.column("firstLaunchAt", .datetime).notNull()
        t.column("lastLaunchAt", .datetime).notNull()
        t.column("lastActiveAt", .datetime).notNull()
        t.column("launchCount", .integer).notNull()
        t.column("appVersion", .text).notNull()
        t.column("previousAppVersion", .text)
      }
    }

    migrator.registerMigration(Migration.v2_trainingProfileAndGyms) { db in
      // One row per user, written step by step during onboarding.
      try db.create(table: Table.trainingProfile) { t in
        t.primaryKey("userID", .text)
          .references(Table.userProfile, onDelete: .cascade)
        t.column("goal", .text)
        t.column("experience", .text)
        t.column("breakLength", .text)
        t.column("daysPerWeek", .integer).notNull()
        t.column("sessionMinutes", .integer).notNull()
        t.column("preferredDays", .jsonText).notNull().defaults(to: "[]")
        t.column("limitationAreas", .jsonText).notNull().defaults(to: "[]")
        t.column("limitationNotes", .text).notNull().defaults(to: "")
        t.column("gobletSquatKg", .double)
        t.column("row500mSeconds", .integer)
        t.column("pushUps", .integer)
        t.column("updatedAt", .datetime).notNull()
        t.column("syncState", .text).notNull().defaults(to: SyncState.pending.rawValue)
      }

      try db.create(table: Table.gym) { t in
        t.primaryKey("id", .text)
        t.column("name", .text).notNull()
        t.column("template", .text).notNull()
        t.column("createdAt", .datetime).notNull()
        t.column("updatedAt", .datetime).notNull()
        t.column("deletedAt", .datetime)
        t.column("syncState", .text).notNull().defaults(to: SyncState.pending.rawValue)
      }

      // One row per item the gym has. Quantity and load ranges become columns here later.
      try db.create(table: Table.gymEquipment) { t in
        t.column("gymID", .text).notNull()
          .references(Table.gym, onDelete: .cascade)
        t.column("equipment", .text).notNull()
        t.primaryKey(["gymID", "equipment"])
      }
    }

    migrator.registerMigration(Migration.v3_gymChoice) { db in
      // When the user last chose to train at each gym. Kept outside `gym`, so choosing a gym
      // is not an edit of it. Device-local, never synced.
      try db.create(table: Table.gymChoice) { t in
        t.primaryKey("gymID", .text)
          .references(Table.gym, onDelete: .cascade)
        t.column("chosenAt", .datetime).notNull()
      }
    }

    migrator.registerMigration(Migration.v4_workout) { db in
      // One row per started session. What was built is a JSON snapshot, so later content or
      // equipment changes never alter it. `gymID` is not a reference: the log outlives the gym.
      try db.create(table: Table.workout) { t in
        t.primaryKey("id", .text)
        t.column("gymID", .text)
        t.column("startedAt", .datetime).notNull().indexed()
        t.column("endedAt", .datetime)
        t.column("activity", .jsonText).notNull()
        t.column("checkIn", .jsonText).notNull()
        t.column("liked", .boolean)
        t.column("note", .text).notNull().defaults(to: "")
        t.column("updatedAt", .datetime).notNull()
        t.column("deletedAt", .datetime)
        t.column("syncState", .text).notNull().defaults(to: SyncState.pending.rawValue)
      }
    }

    migrator.registerMigration(Migration.v5_shoulderLimit) { db in
      // False is the stricter answer, so saved profiles keep what they had.
      try db.alter(table: Table.trainingProfile) { t in
        t.add(column: "shoulderOverheadOnly", .boolean).notNull().defaults(to: false)
      }
    }

    migrator.registerMigration(Migration.v6_workoutProgress) { db in
      // JSON of `WorkoutProgress`: which parts are done or skipped. Older workouts have no marks.
      try db.alter(table: Table.workout) { t in
        t.add(column: "progress", .jsonText).notNull().defaults(to: "{}")
      }
    }
    return migrator
  }

  public enum Migration {
    public static let v1_user = "v1_user"
    public static let v2_trainingProfileAndGyms = "v2_trainingProfileAndGyms"
    public static let v3_gymChoice = "v3_gymChoice"
    public static let v4_workout = "v4_workout"
    public static let v5_shoulderLimit = "v5_shoulderLimit"
    public static let v6_workoutProgress = "v6_workoutProgress"
  }

  public enum Table {
    public static let userProfile = "userProfile"
    public static let onboardingProgress = "onboardingProgress"
    public static let appUsage = "appUsage"
    public static let trainingProfile = "trainingProfile"
    public static let gym = "gym"
    public static let gymEquipment = "gymEquipment"
    public static let gymChoice = "gymChoice"
    public static let workout = "workout"
  }
}
