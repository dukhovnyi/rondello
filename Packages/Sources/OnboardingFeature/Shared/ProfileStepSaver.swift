import Dependencies
import LoggerClient
import Models
import UserClient

/// Saves the training profile for a step screen. Shared so every step handles failure the same way.
/// Keep it as a stored property of the model: its dependencies are captured when it is created,
/// so it sees the same overrides as the model (`withDependencies(from:)`, tests, previews).
struct ProfileStepSaver {
  @Dependency(\.userClient) private var userClient
  @Dependency(\.logger) private var logger

  /// `true` when the profile is on disk; `false` after logging the failure.
  func save(_ profile: TrainingProfile, step: OnboardingStep) async -> Bool {
    do {
      try await userClient.saveTrainingProfile(profile)
      return true
    } catch {
      logger.error("Saving \(step.rawValue) failed: \(error)", category: .onboarding)
      return false
    }
  }
}
