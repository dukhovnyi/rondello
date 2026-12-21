import Foundation
import Models
import TestSupport
import Testing

struct OnboardingProgressTests {
  @Test func notStartedBeginsWithFirstStep() {
    #expect(OnboardingProgress.notStarted.nextStep == .goal)
    #expect(!OnboardingProgress.notStarted.isCompleted)
  }

  @Test func nextStepSkipsCompletedStepsInOrder() {
    let progress = OnboardingProgress(completedSteps: [.goal, .schedule])
    #expect(progress.nextStep == .startingPoint)
    let throughGym = OnboardingProgress(completedSteps: [.goal, .startingPoint, .schedule, .limitations, .gym])
    #expect(throughGym.nextStep == .equipment)
  }

  @Test func allStepsDoneButNotFinishedHasNoNextStepYetIsNotCompleted() {
    let progress = OnboardingProgress(completedSteps: Set(OnboardingStep.allCases))
    #expect(progress.nextStep == nil)
    #expect(!progress.isCompleted)
  }

  @Test func completedHasNoNextStep() {
    let progress = OnboardingProgress(completedSteps: [.goal], completedAt: .mockNow)
    #expect(progress.isCompleted)
    #expect(progress.nextStep == nil)
  }
}
