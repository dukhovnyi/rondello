import Dependencies
import GymClient
import Models
import UserClient

/// Changes the active gym: the one the plan is built for (`UserProfile.homeGymID`).
/// Keep it as a stored property of the model: its dependencies are captured when it is created,
/// so it sees the same overrides as the model (`withDependencies(from:)`, tests, previews).
struct ActiveGymSaver {
  @Dependency(\.gymClient) private var gymClient
  @Dependency(\.userClient) private var userClient

  /// "Train here from now on": also today's gym, otherwise Today would keep an earlier choice.
  /// Safe to repeat after a failure.
  func makeActive(_ id: Gym.ID) async throws {
    try await gymClient.chooseGym(id)
    guard var user = try await userClient.fetchUser() else { throw UserClientError.userNotFound }
    guard user.homeGymID != id else { return }
    user.homeGymID = id
    _ = try await userClient.updateUser(user)
  }

  /// After `id` was deleted: the plan has no gym until the user picks another one.
  func clearIfActive(_ id: Gym.ID) async throws {
    guard var user = try await userClient.fetchUser(), user.homeGymID == id else { return }
    user.homeGymID = nil
    _ = try await userClient.updateUser(user)
  }
}
