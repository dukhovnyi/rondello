import AppUsageClient
import AppUsageClientLive
import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import LocalDatabase
import Models
import Testing

private let start = Date(timeIntervalSince1970: 1_767_225_600)

@Suite(.dependencies { $0.date.now = start })
struct AppUsageClientLiveTests {
  let client = AppUsageClient.live(database: .inMemory())

  @Test func nothingRecordedBeforeFirstLaunch() async throws {
    #expect(try await client.fetch() == nil)
  }

  @Test func firstLaunchCreatesUsage() async throws {
    let usage = try await client.recordLaunch("1.0 (1)")
    expectNoDifference(
      usage,
      AppUsage(firstLaunchAt: start, lastLaunchAt: start, lastActiveAt: start, launchCount: 1, appVersion: "1.0 (1)")
    )
    #expect(usage.isFirstLaunch)
  }

  @Test func laterLaunchCountsAndRemembersPreviousVersion() async throws {
    _ = try await client.recordLaunch("1.0 (1)")
    let later = start.addingTimeInterval(86_400)
    let usage = try await withDependencies { $0.date.now = later } operation: {
      try await client.recordLaunch("1.1 (2)")
    }

    expectNoDifference(
      usage,
      AppUsage(
        firstLaunchAt: start,
        lastLaunchAt: later,
        lastActiveAt: later,
        launchCount: 2,
        appVersion: "1.1 (2)",
        previousAppVersion: "1.0 (1)"
      )
    )
    #expect(usage.isFirstLaunchOfThisVersion)
  }

  @Test func activityUpdatesLastActiveOnly() async throws {
    _ = try await client.recordLaunch("1.0 (1)")
    let later = start.addingTimeInterval(120)
    try await withDependencies { $0.date.now = later } operation: {
      try await client.recordActivity()
    }

    let usage = try #require(try await client.fetch())
    #expect(usage.lastActiveAt == later)
    #expect(usage.lastLaunchAt == start)
    #expect(usage.launchCount == 1)
  }

  @Test func activityBeforeFirstLaunchIsIgnored() async throws {
    try await client.recordActivity()
    #expect(try await client.fetch() == nil)
  }
}
