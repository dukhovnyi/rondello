import Dependencies
import ExerciseLibrary
import Foundation
import GRDB
import IssueReporting
import LocalDatabase
import LoggerClient
import Models
import PlanClient
import Programming

extension PlanClient: DependencyKey {
  public static var liveValue: PlanClient {
    @Dependency(\.appDatabase) var database
    return .live(database: database)
  }

  public static func live(database: AppDatabase) -> PlanClient {
    // Loaded on first use; loading fails only if the app bundle is broken.
    let engine: @Sendable () throws -> WorkoutEngine = { try bundledEngine.get() }
    return PlanClient(
      nextSession: { profile, gym in
        @Dependency(\.date.now) var now
        let history = try await database.read { try history(in: $0) }
        return try engine().preview(profile: profile, equipment: gym.equipment, history: history, now: now)
      },
      latestWorkout: {
        try await database.read { try history(in: $0, limit: 5).first }
      },
      earlierSession: { workout in
        @Dependency(\.calendar) var calendar
        return try await database.read { [calendar] db in
          try history(in: db, limit: 10).first {
            $0.startedAt < workout.startedAt && calendar.isDate($0.startedAt, inSameDayAs: workout.startedAt)
          }
        }
      },
      workouts: {
        try await database.read { try history(in: $0, limit: nil) }
      },
      forecast: { profile, gym, dates in
        let history = try await database.read { try history(in: $0) }
        return try engine().forecast(profile: profile, equipment: gym.equipment, history: history, dates: dates)
      },
      startWorkout: { profile, gym, checkIn in
        try await start(isSecond: false, profile: profile, gym: gym, checkIn: checkIn, engine: engine(), in: database)
      },
      startSecondWorkout: { profile, gym, checkIn in
        try await start(isSecond: true, profile: profile, gym: gym, checkIn: checkIn, engine: engine(), in: database)
      },
      startRecoveryWalk: { checkIn in
        @Dependency(\.date.now) var now
        @Dependency(\.calendar) var calendar
        @Dependency(\.uuid) var uuid
        let workout = Workout(
          id: Workout.ID(uuid()),
          activity: .recoveryWalk(minutes: try engine().content.sessionRules.recoveryWalkMinutes),
          checkIn: checkIn,
          startedAt: now
        )
        return try await database.write { [now, calendar] db in
          guard try finishedStarts(on: now, calendar: calendar, in: db) < Workout.maxPerDay
          else { throw PlanClientError.alreadyStarted }
          try WorkoutRecord(workout, updatedAt: now).insert(db)
          return workout
        }
      },
      saveProgress: { id, progress in
        @Dependency(\.date.now) var now
        try await database.write { [now] db in
          var record = try record(id, in: db)
          try record.setProgress(progress)
          try save(&record, at: now, in: db)
        }
      },
      finishWorkout: { workout, endedAt in
        @Dependency(\.calendar) var calendar
        return try await database.write { [calendar] db in
          var record = try record(workout.id, in: db)
          guard record.isActive(at: endedAt, calendar: calendar) else { throw PlanClientError.closed }
          record.endedAt = max(endedAt, record.startedAt)
          try record.setProgress(workout.progress)
          try save(&record, at: endedAt, in: db)
          return try record.workout()
        }
      },
      cancelWorkout: { id in
        @Dependency(\.date.now) var now
        try await database.write { [now] db in
          var record = try record(id, in: db)
          guard record.endedAt == nil, now < record.startedAt.addingTimeInterval(Workout.cancelWindow)
          else { throw PlanClientError.closed }
          record.deletedAt = now
          try save(&record, at: now, in: db)
        }
      },
      saveReview: { id, review in
        @Dependency(\.date.now) var now
        try await database.write { [now] db in
          var record = try record(id, in: db)
          record.liked = review.liked
          record.note = review.note
          try save(&record, at: now, in: db)
        }
      },
      movementInfo: { items in
        let content = try engine().content
        return items.reduce(into: [:]) { $0[$1] = content.info(for: $1) }
      },
      resetToday: {
        @Dependency(\.date.now) var now
        @Dependency(\.calendar) var calendar
        try await database.write { [now, calendar] db in
          for var record in try blockingStarts(on: now, calendar: calendar, in: db) {
            record.deletedAt = now
            try save(&record, at: now, in: db)
          }
        }
      }
    )
  }
}

private let bundledEngine = Result { WorkoutEngine(content: try ExerciseLibrary.bundled()) }

/// Newest first. The default limit is enough for the queue, variety and return mode.
private func history(in db: Database, limit: Int? = 200) throws -> [Workout] {
  let request = limit.map { notDeleted.limit($0) } ?? notDeleted
  return try request.fetchAll(db).compactMap { record in
    do {
      return try record.workout()
    } catch {
      // Written by a newer build: skipped, and the row stays as it is.
      @Dependency(\.logger) var logger
      logger.error("Skipping an unreadable workout: \(type(of: error))", category: .persistence)
      return nil
    }
  }
}

private var notDeleted: QueryInterfaceRequest<WorkoutRecord> {
  WorkoutRecord
    .filter(WorkoutRecord.Columns.deletedAt == nil)
    .order(WorkoutRecord.Columns.startedAt.desc)
}

/// Sessions that count for this day: started today, or still open after midnight.
private func blockingStarts(on date: Date, calendar: Calendar, in db: Database) throws -> [WorkoutRecord] {
  let since = calendar.startOfDay(for: date).addingTimeInterval(-Workout.minimumOpenTime)
  return try notDeleted.filter(WorkoutRecord.Columns.startedAt >= since).fetchAll(db).filter {
    calendar.isDate($0.startedAt, inSameDayAs: date) || $0.isActive(at: date, calendar: calendar)
  }
}

/// How many sessions of this day are over. Throws `alreadyStarted` while one is open.
private func finishedStarts(on date: Date, calendar: Calendar, in db: Database) throws -> Int {
  let starts = try blockingStarts(on: date, calendar: calendar, in: db)
  guard !starts.contains(where: { $0.isActive(at: date, calendar: calendar) })
  else { throw PlanClientError.alreadyStarted }
  return starts.count
}

private func start(
  isSecond: Bool,
  profile: TrainingProfile,
  gym: Gym,
  checkIn: CheckIn,
  engine: WorkoutEngine,
  in database: AppDatabase
) async throws -> WorkoutStart {
  @Dependency(\.date.now) var now
  @Dependency(\.calendar) var calendar
  @Dependency(\.uuid) var uuid
  let id = Workout.ID(uuid())
  // Counting the day's sessions, building and saving are one transaction, so the limit holds.
  return try await database.write { [now, calendar] db in
    guard try finishedStarts(on: now, calendar: calendar, in: db) == (isSecond ? 1 : 0)
    else { throw PlanClientError.alreadyStarted }
    let history = try history(in: db)
    let earlierToday = isSecond ? history.first { calendar.isDate($0.startedAt, inSameDayAs: now) } : nil
    // Written by a newer build: without knowing what it was, a second one is not safe to build.
    if isSecond, earlierToday == nil { throw PlanClientError.alreadyStarted }
    let request = WorkoutRequest(
      profile: profile,
      equipment: gym.equipment,
      checkIn: checkIn,
      history: history,
      earlierToday: earlierToday,
      now: now,
      seed: seed(from: id.rawValue)
    )
    switch engine.build(request, onInvalid: report) {
    case let .rest(reason):
      return .restAdvised(reason)
    case let .workout(plan):
      let workout = Workout(id: id, activity: .training(plan), gymID: gym.id, checkIn: checkIn, startedAt: now)
      try WorkoutRecord(workout, updatedAt: now).insert(db)
      return .started(workout)
    }
  }
}

private func record(_ id: Workout.ID, in db: Database) throws -> WorkoutRecord {
  guard let record = try WorkoutRecord.fetchOne(db, key: id.rawValue.uuidString.lowercased()), record.deletedAt == nil
  else { throw PlanClientError.closed }
  return record
}

private func save(_ record: inout WorkoutRecord, at date: Date, in db: Database) throws {
  record.updatedAt = date
  record.syncState = .pending
  try record.update(db)
}

/// The workout's id is its seed, so any stored workout can be rebuilt while debugging.
private func seed(from id: UUID) -> UInt64 {
  withUnsafeBytes(of: id.uuid) { $0.reduce(0) { ($0 &* 31) &+ UInt64($1) } }
}

@Sendable private func report(_ violations: [WorkoutViolation]) {
  @Dependency(\.logger) var logger
  logger.error("Built an invalid workout, using the easy one: \(violations)", category: .persistence)
  reportIssue("Built an invalid workout: \(violations)")
}
