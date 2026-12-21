import Dependencies
import DependenciesMacros
import Models

/// Device-local launch and activity bookkeeping (first launch, last use, upgrades).
@DependencyClient
public struct AppUsageClient: Sendable {
  /// Records an app launch and returns the updated usage. Call once per process start.
  public var recordLaunch: @Sendable (_ appVersion: String) async throws -> AppUsage
  /// Records that the app was in use now (became active or went to the background).
  public var recordActivity: @Sendable () async throws -> Void
  /// Usage so far, or `nil` before the first `recordLaunch`.
  public var fetch: @Sendable () async throws -> AppUsage?
}

extension AppUsageClient: TestDependencyKey {
  public static let testValue = AppUsageClient()

  public static let previewValue = AppUsageClient(
    recordLaunch: { version in .preview(appVersion: version) },
    recordActivity: {},
    fetch: { .preview(appVersion: "1.0") }
  )
}

extension DependencyValues {
  public var appUsageClient: AppUsageClient {
    get { self[AppUsageClient.self] }
    set { self[AppUsageClient.self] = newValue }
  }
}
