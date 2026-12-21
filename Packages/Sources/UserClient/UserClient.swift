import Dependencies
import DependenciesMacros
import Models

/// The local user: profile and onboarding progress.
///
/// Offline-first: every call reads and writes the on-device database only. There is a single
/// local user per install; `ensureUser()` creates it on first launch.
@DependencyClient
public struct UserClient: Sendable {
  /// Returns the local user, creating it (with empty onboarding progress) if this is the first launch.
  public var ensureUser: @Sendable () async throws -> UserProfile
  /// The local user, or `nil` before `ensureUser()` ran.
  public var fetchUser: @Sendable () async throws -> UserProfile?
  /// Saves the editable fields of `profile` and returns it with a fresh `updatedAt`.
  /// Throws `UserClientError.userNotFound` if the profile does not exist.
  public var updateUser: @Sendable (_ profile: UserProfile) async throws -> UserProfile
  /// Emits the current user now and after every change.
  public var observeUser: @Sendable () -> AsyncThrowingStream<UserProfile?, any Error> = { .finished() }

  /// The local user's training profile; `.empty` until onboarding saves the first answer.
  public var fetchTrainingProfile: @Sendable () async throws -> TrainingProfile
  /// Saves the whole profile. Throws `UserClientError.userNotFound` before `ensureUser()`.
  public var saveTrainingProfile: @Sendable (_ profile: TrainingProfile) async throws -> Void

  public var onboardingProgress: @Sendable () async throws -> OnboardingProgress
  public var completeOnboardingStep: @Sendable (_ step: OnboardingStep) async throws -> OnboardingProgress
  public var completeOnboarding: @Sendable () async throws -> OnboardingProgress
}

extension UserClient: TestDependencyKey {
  /// Every endpoint fails the test unless overridden.
  public static let testValue = UserClient()

  public static var previewValue: UserClient {
    let user = LockIsolated(UserProfile.preview)
    let progress = LockIsolated(OnboardingProgress.notStarted)
    let trainingProfile = LockIsolated(TrainingProfile.empty)
    return UserClient(
      ensureUser: { user.value },
      fetchUser: { user.value },
      updateUser: { profile in
        user.setValue(profile)
        return profile
      },
      observeUser: { AsyncThrowingStream { $0.yield(user.value) } },
      fetchTrainingProfile: { trainingProfile.value },
      saveTrainingProfile: { trainingProfile.setValue($0) },
      onboardingProgress: { progress.value },
      completeOnboardingStep: { step in
        progress.withValue { $0.completedSteps.insert(step) }
        return progress.value
      },
      completeOnboarding: {
        progress.withValue { $0.completedAt = UserProfile.preview.createdAt }
        return progress.value
      }
    )
  }
}

extension DependencyValues {
  public var userClient: UserClient {
    get { self[UserClient.self] }
    set { self[UserClient.self] = newValue }
  }
}
