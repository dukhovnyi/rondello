import Foundation
import Models

extension AppUsage {
  static func preview(appVersion: String) -> AppUsage {
    let date = Date(timeIntervalSince1970: 1_767_225_600)
    return AppUsage(
      firstLaunchAt: date,
      lastLaunchAt: date,
      lastActiveAt: date,
      launchCount: 1,
      appVersion: appVersion
    )
  }
}
