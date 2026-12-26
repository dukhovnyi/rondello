import Foundation
import GRDB
import LocalDatabase
import Models

/// Row of `workout`.
struct WorkoutRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.workout

  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var id: UUID
  var gymID: UUID?
  var startedAt: Date
  var endedAt: Date?
  /// JSON of `Workout.Activity`. Text, so a snapshot this build cannot read never blocks the row.
  var activity: String
  /// JSON of `CheckIn`.
  var checkIn: String
  /// JSON of `WorkoutProgress.marks`.
  var progress: String
  var liked: Bool?
  var note: String
  var updatedAt: Date
  var deletedAt: Date?
  var syncState: SyncState

  enum Columns {
    static let startedAt = Column("startedAt")
    static let deletedAt = Column("deletedAt")
  }
}

extension WorkoutRecord {
  init(_ workout: Workout, updatedAt: Date) throws {
    self.init(
      id: workout.id.rawValue,
      gymID: workout.gymID?.rawValue,
      startedAt: workout.startedAt,
      endedAt: workout.endedAt,
      activity: try Self.json(workout.activity),
      checkIn: try Self.json(workout.checkIn),
      progress: try Self.json(workout.progress.marks),
      liked: workout.review?.liked,
      note: workout.review?.note ?? "",
      updatedAt: updatedAt,
      deletedAt: nil,
      syncState: .pending
    )
  }

  func workout() throws -> Workout {
    let decoder = JSONDecoder()
    return Workout(
      id: Workout.ID(id),
      activity: try decoder.decode(Workout.Activity.self, from: Data(activity.utf8)),
      gymID: gymID.map(Gym.ID.init(_:)),
      checkIn: try decoder.decode(CheckIn.self, from: Data(checkIn.utf8)),
      startedAt: startedAt,
      endedAt: endedAt,
      review: liked == nil && note.isEmpty ? nil : WorkoutReview(liked: liked, note: note),
      progress: decodedProgress
    )
  }

  mutating func setProgress(_ progress: WorkoutProgress) throws {
    self.progress = try Self.json(progress.marks)
  }

  /// Marks this build cannot read must not hide the workout itself.
  private var decodedProgress: WorkoutProgress {
    let marks = try? JSONDecoder().decode([Int: WorkoutProgress.Mark].self, from: Data(progress.utf8))
    return WorkoutProgress(marks: marks ?? [:])
  }

  /// The same rule as `Workout.isActive`, without decoding the snapshot.
  func isActive(at date: Date, calendar: Calendar) -> Bool {
    endedAt == nil && date < Workout.closingTime(startedAt: startedAt, calendar: calendar)
  }

  private static func json(_ value: some Encodable) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try encoder.encode(value), as: UTF8.self)
  }
}
