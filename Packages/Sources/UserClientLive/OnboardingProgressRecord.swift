import Foundation
import GRDB
import LocalDatabase
import Models

/// Row of `onboardingProgress`, one per user.
struct OnboardingProgressRecord: Codable, Equatable, Sendable, FetchableRecord, PersistableRecord {
  static let databaseTableName = AppDatabase.Table.onboardingProgress
  /// Text UUIDs: readable, and the same form Postgres uses when rows sync.
  static func databaseUUIDEncodingStrategy(for column: String) -> DatabaseUUIDEncodingStrategy {
    .lowercaseString
  }

  var userID: UUID
  /// Raw values of `OnboardingStep`, sorted so the stored JSON is stable.
  var completedSteps: [String]
  var completedAt: Date?
  var updatedAt: Date
}

extension OnboardingProgressRecord {
  init(userID: UUID, progress: OnboardingProgress, updatedAt: Date) {
    self.init(
      userID: userID,
      completedSteps: progress.completedSteps.map(\.rawValue).sorted(),
      completedAt: progress.completedAt,
      updatedAt: updatedAt
    )
  }
}

extension OnboardingProgress {
  init(_ record: OnboardingProgressRecord) {
    self.init(
      // Steps removed in a later build are ignored, not an error.
      completedSteps: Set(record.completedSteps.compactMap(OnboardingStep.init(rawValue:))),
      completedAt: record.completedAt
    )
  }
}
