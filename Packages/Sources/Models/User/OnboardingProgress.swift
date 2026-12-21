import Foundation

/// How far the user got through onboarding, so an interrupted onboarding resumes where it stopped.
public struct OnboardingProgress: Hashable, Codable, Sendable {
  public var completedSteps: Set<OnboardingStep>
  public var completedAt: Date?

  public init(completedSteps: Set<OnboardingStep> = [], completedAt: Date? = nil) {
    self.completedSteps = completedSteps
    self.completedAt = completedAt
  }

  public static let notStarted = OnboardingProgress()

  public var isCompleted: Bool { completedAt != nil }

  /// The first step not done yet, or `nil` once onboarding is completed.
  public var nextStep: OnboardingStep? {
    guard !isCompleted else { return nil }
    return OnboardingStep.allCases.first { !completedSteps.contains($0) }
  }
}
