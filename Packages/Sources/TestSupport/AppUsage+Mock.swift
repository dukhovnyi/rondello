import Foundation
import Models

extension AppUsage {
  public static func mock(
    launchCount: Int = 1,
    appVersion: String = "1.0 (1)",
    previousAppVersion: String? = nil,
    at date: Date = .mockNow
  ) -> Self {
    AppUsage(
      firstLaunchAt: date,
      lastLaunchAt: date,
      lastActiveAt: date,
      launchCount: launchCount,
      appVersion: appVersion,
      previousAppVersion: previousAppVersion
    )
  }
}
