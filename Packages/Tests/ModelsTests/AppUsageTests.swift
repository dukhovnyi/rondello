import Models
import TestSupport
import Testing

struct AppUsageTests {
  @Test(arguments: [
    (launchCount: 1, previous: nil as String?, firstLaunch: true, firstOfVersion: false),
    (launchCount: 2, previous: "1.0 (1)", firstLaunch: false, firstOfVersion: false),
    (launchCount: 3, previous: "0.9 (7)", firstLaunch: false, firstOfVersion: true),
  ])
  func launchFlags(launchCount: Int, previous: String?, firstLaunch: Bool, firstOfVersion: Bool) {
    let usage = AppUsage.mock(launchCount: launchCount, appVersion: "1.0 (1)", previousAppVersion: previous)
    #expect(usage.isFirstLaunch == firstLaunch)
    #expect(usage.isFirstLaunchOfThisVersion == firstOfVersion)
  }
}
