import Dependencies
import DependenciesMacros
import Models

/// Gyms and the equipment each one has. Offline-first: reads and writes the on-device database.
@DependencyClient
public struct GymClient: Sendable {
  /// Gyms that were not deleted, oldest first.
  public var fetchGyms: @Sendable () async throws -> [Gym]
  public var fetchGym: @Sendable (_ id: Gym.ID) async throws -> Gym?
  /// Inserts or updates `gym` and replaces its equipment list in one transaction.
  /// Returns it with a fresh `updatedAt`.
  public var saveGym: @Sendable (_ gym: Gym) async throws -> Gym
}

extension GymClient: TestDependencyKey {
  public static let testValue = GymClient()

  public static var previewValue: GymClient {
    let gyms = LockIsolated<[Gym.ID: Gym]>([Gym.preview.id: .preview])
    return GymClient(
      fetchGyms: { gyms.value.values.sorted { $0.createdAt < $1.createdAt } },
      fetchGym: { gyms.value[$0] },
      saveGym: { gym in
        gyms.withValue { $0[gym.id] = gym }
        return gym
      }
    )
  }
}

extension DependencyValues {
  public var gymClient: GymClient {
    get { self[GymClient.self] }
    set { self[GymClient.self] = newValue }
  }
}
