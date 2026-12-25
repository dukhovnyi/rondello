import GymClient
import Models

extension GymClient {
  /// Where the user trained last, then the gym the plan is built for, then any gym.
  ///
  /// Training somewhere else goes through "Train here today", so the last choice is the last workout's gym.
  func defaultGym(planned: Gym.ID?) async throws -> Gym? {
    for id in [try await lastChosenGymID(), planned].compactMap({ $0 }) {
      if let gym = try await fetchGym(id) { return gym }
    }
    return try await fetchGyms().first
  }
}
