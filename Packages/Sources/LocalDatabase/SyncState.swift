import GRDB

/// Where a row stands relative to the backend. Sync itself is not built yet; rows start `pending`.
public enum SyncState: String, Codable, Sendable, DatabaseValueConvertible {
  /// Changed locally, not yet confirmed by the server.
  case pending
  /// Matches the server copy.
  case synced
}
