import Dependencies
import Foundation
import GRDB

/// The app's single on-device SQLite database.
///
/// Opened lazily on first use and migrated to the latest schema before anyone can read it.
/// If opening fails (disk full, file protection, corrupt file) the error is thrown to the caller
/// and the next call tries again; the app never falls back to a throwaway in-memory store,
/// because writes that silently vanish would break "never lose user data".
///
/// Only `*ClientLive` targets use this type. Features see client interfaces and `Models` only.
public final class AppDatabase: Sendable {
  private let open: @Sendable () throws -> any DatabaseWriter
  private let cachedWriter = LockIsolated<(any DatabaseWriter)?>(nil)

  /// - Parameter open: Creates the connection. Migrations run after it returns.
  public init(open: @escaping @Sendable () throws -> any DatabaseWriter) {
    self.open = open
  }

  /// The migrated connection, opening it on first use.
  public func writer() throws -> any DatabaseWriter {
    try cachedWriter.withValue { cached in
      if let cached { return cached }
      let writer = try open()
      try Self.migrator.migrate(writer)
      cached = writer
      return writer
    }
  }

  public func read<T: Sendable>(_ value: @escaping @Sendable (Database) throws -> T) async throws -> T {
    try await writer().read(value)
  }

  /// Runs `updates` in a single transaction: all of it commits, or none of it does.
  public func write<T: Sendable>(_ updates: @escaping @Sendable (Database) throws -> T) async throws -> T {
    try await writer().write(updates)
  }

  /// Emits the tracked value now and after every committed change that affects it.
  public func observe<T: Sendable & Equatable>(
    _ value: @escaping @Sendable (Database) throws -> T
  ) -> AsyncThrowingStream<T, any Error> {
    AsyncThrowingStream { continuation in
      let task = Task {
        do {
          let observation = ValueObservation.tracking(value).removeDuplicates()
          for try await element in observation.values(in: try writer()) {
            continuation.yield(element)
          }
          continuation.finish()
        } catch {
          continuation.finish(throwing: error)
        }
      }
      continuation.onTermination = { _ in task.cancel() }
    }
  }
}

extension AppDatabase {
  /// The database file in Application Support (included in device backups).
  public static func onDisk(
    directory: @escaping @Sendable () throws -> URL = defaultDirectory
  ) -> AppDatabase {
    AppDatabase {
      let directory = try directory()
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
      let url = directory.appending(path: "rondello.sqlite")
      return try DatabasePool(path: url.path(percentEncoded: false), configuration: .rondello)
    }
  }

  /// A fresh, empty database that lives as long as this instance. For tests and previews.
  public static func inMemory() -> AppDatabase {
    AppDatabase { try DatabaseQueue(configuration: .rondello) }
  }

  @Sendable public static func defaultDirectory() throws -> URL {
    try FileManager.default
      .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appending(path: "Database", directoryHint: .isDirectory)
  }
}

extension Configuration {
  static var rondello: Configuration {
    var configuration = Configuration()
    configuration.foreignKeysEnabled = true
    configuration.label = "Rondello"
    return configuration
  }
}
