public struct LogEntry: Equatable, Sendable {
  public var level: LogLevel
  public var category: LogCategory
  public var message: String

  public init(level: LogLevel, category: LogCategory, message: String) {
    self.level = level
    self.category = category
    self.message = message
  }
}
