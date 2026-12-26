import Dependencies
import Foundation
import LoggerClient
import os

extension LoggerClient: DependencyKey {
  public static let liveValue: LoggerClient = {
    let subsystem = Bundle.main.bundleIdentifier ?? "Rondello"
    let loggers = LockIsolated<[LogCategory: Logger]>([:])
    return LoggerClient { entry in
      let logger = loggers.withValue { cache in
        if let logger = cache[entry.category] { return logger }
        let logger = Logger(subsystem: subsystem, category: entry.category.rawValue)
        cache[entry.category] = logger
        return logger
      }
      logger.log(level: entry.level.osLogType, "\(entry.message, privacy: .public)")
    }
  }()
}

extension LogLevel {
  var osLogType: OSLogType {
    switch self {
    case .debug: .debug
    case .info: .info
    case .error: .error
    case .fault: .fault
    }
  }
}
