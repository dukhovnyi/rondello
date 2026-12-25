import Dependencies
import DependenciesMacros

/// The app icon on the Home Screen. The system remembers the choice, so nothing is stored here.
@DependencyClient
public struct AppIconClient: Sendable {
  public var current: @Sendable () async -> AppIcon = { .light }
  /// The system confirms the change with its own alert.
  public var set: @Sendable (_ icon: AppIcon) async throws -> Void
}

extension AppIconClient: TestDependencyKey {
  public static let testValue = AppIconClient()
  public static var previewValue: AppIconClient {
    let icon = LockIsolated(AppIcon.light)
    return AppIconClient(current: { icon.value }, set: { icon.setValue($0) })
  }
}

extension DependencyValues {
  public var appIconClient: AppIconClient {
    get { self[AppIconClient.self] }
    set { self[AppIconClient.self] = newValue }
  }
}
