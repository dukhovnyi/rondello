import Dependencies
import DependenciesMacros

/// Structured logging. The only way features and clients write diagnostics (no `print`).
///
/// Messages are logged as public text so they are readable in field diagnostics:
/// never put personal data (names, notes, health data) into a message.
@DependencyClient
public struct LoggerClient: Sendable {
  public var log: @Sendable (_ entry: LogEntry) -> Void
}

extension LoggerClient {
  public func error(_ message: String, category: LogCategory) {
    log(LogEntry(level: .error, category: category, message: message))
  }

  public func info(_ message: String, category: LogCategory) {
    log(LogEntry(level: .info, category: category, message: message))
  }
}

extension LoggerClient: TestDependencyKey {
  /// Fails the test on any log not expected by an override.
  public static let testValue = LoggerClient()
  public static let previewValue = LoggerClient(log: { _ in })
}

extension DependencyValues {
  public var logger: LoggerClient {
    get { self[LoggerClient.self] }
    set { self[LoggerClient.self] = newValue }
  }
}
