import Foundation

/// How this device has used the app. Device-local: never synced.
public struct AppUsage: Hashable, Codable, Sendable {
  public var firstLaunchAt: Date
  public var lastLaunchAt: Date
  /// Last time the app became active or went to the background.
  public var lastActiveAt: Date
  public var launchCount: Int
  public var appVersion: String
  /// Version that ran the launch before this one; `nil` on the first launch.
  public var previousAppVersion: String?

  public init(
    firstLaunchAt: Date,
    lastLaunchAt: Date,
    lastActiveAt: Date,
    launchCount: Int,
    appVersion: String,
    previousAppVersion: String? = nil
  ) {
    self.firstLaunchAt = firstLaunchAt
    self.lastLaunchAt = lastLaunchAt
    self.lastActiveAt = lastActiveAt
    self.launchCount = launchCount
    self.appVersion = appVersion
    self.previousAppVersion = previousAppVersion
  }

  public var isFirstLaunch: Bool { launchCount == 1 }

  /// `true` on the first launch after the app was updated.
  public var isFirstLaunchOfThisVersion: Bool {
    previousAppVersion != nil && previousAppVersion != appVersion
  }
}
