import Foundation

extension Date {
  /// 2026-01-01 00:00:00 UTC. Whole seconds, so it survives a round trip through SQLite.
  public static let mockNow = Date(timeIntervalSince1970: 1_767_225_600)
}
