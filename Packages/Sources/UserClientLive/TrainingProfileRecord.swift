import Foundation
import GRDB
import LocalDatabase
import Models

/// Row of `trainingProfile`, one per user.
struct TrainingProfileRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.trainingProfile

  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var userID: UUID
  var goal: String?
  var experience: String?
  var breakLength: String?
  var daysPerWeek: Int
  var sessionMinutes: Int
  /// Raw values, sorted so the stored JSON is stable.
  var preferredDays: [String]
  var limitationAreas: [String]
  var shoulderOverheadOnly: Bool
  var limitationNotes: String
  var gobletSquatKg: Double?
  var row500mSeconds: Int?
  var pushUps: Int?
  var updatedAt: Date
  var syncState: SyncState
}

extension TrainingProfileRecord {
  init(userID: UUID, profile: TrainingProfile, updatedAt: Date) {
    self.init(
      userID: userID,
      goal: profile.goal?.rawValue,
      experience: profile.experience?.rawValue,
      breakLength: profile.breakLength?.rawValue,
      daysPerWeek: profile.schedule.daysPerWeek,
      sessionMinutes: profile.schedule.sessionMinutes,
      preferredDays: profile.schedule.preferredDays.map(\.rawValue).sorted(),
      limitationAreas: profile.limitations.areas.map(\.rawValue).sorted(),
      shoulderOverheadOnly: profile.limitations.shoulderOverheadOnly,
      limitationNotes: profile.limitations.notes,
      gobletSquatKg: profile.baseline.gobletSquatKg,
      row500mSeconds: profile.baseline.row500mSeconds,
      pushUps: profile.baseline.pushUps,
      updatedAt: updatedAt,
      syncState: .pending
    )
  }
}

extension TrainingProfile {
  /// Values a newer build wrote and this build does not know are dropped, not an error.
  init(_ record: TrainingProfileRecord) {
    self.init(
      goal: record.goal.flatMap(TrainingGoal.init(rawValue:)),
      experience: record.experience.flatMap(ExperienceLevel.init(rawValue:)),
      breakLength: record.breakLength.flatMap(BreakLength.init(rawValue:)),
      schedule: TrainingSchedule(
        daysPerWeek: record.daysPerWeek,
        sessionMinutes: record.sessionMinutes,
        preferredDays: Set(record.preferredDays.compactMap(Weekday.init(rawValue:)))
      ),
      limitations: Limitations(
        areas: Set(record.limitationAreas.compactMap(BodyArea.init(rawValue:))),
        shoulderOverheadOnly: record.shoulderOverheadOnly,
        notes: record.limitationNotes
      ),
      baseline: BaselineTests(
        gobletSquatKg: record.gobletSquatKg,
        row500mSeconds: record.row500mSeconds,
        pushUps: record.pushUps
      )
    )
  }
}
