import Dependencies

extension DependencyValues {
  /// The database every `*ClientLive` reads and writes. Tests get a fresh in-memory one.
  public var appDatabase: AppDatabase {
    get { self[AppDatabaseKey.self] }
    set { self[AppDatabaseKey.self] = newValue }
  }
}

private enum AppDatabaseKey: DependencyKey {
  static let liveValue = AppDatabase.onDisk()
  static var testValue: AppDatabase { .inMemory() }
  static var previewValue: AppDatabase { .inMemory() }
}
