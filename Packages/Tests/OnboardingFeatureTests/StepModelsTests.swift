import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import Models
@testable import OnboardingFeature
import TestSupport
import Testing
import UserClient

@MainActor
struct StartingPointModelTests {
  @Test func needsExperience() {
    let model = StartingPointModel(profile: .empty)
    #expect(!model.canContinue)
    model.experienceTapped(.new)
    #expect(model.canContinue)
  }

  @Test func returningNeedsBreakLength() {
    let model = StartingPointModel(profile: TrainingProfile(experience: .some))
    model.returningToggled(true)
    #expect(!model.canContinue)
    model.breakLengthTapped(.overTwoYears)
    #expect(model.canContinue)
  }

  @Test func turningReturnOffClearsBreakLength() {
    let model = StartingPointModel(profile: TrainingProfile(experience: .some, breakLength: .underSixMonths))
    #expect(model.isReturning)
    model.returningToggled(false)
    #expect(model.breakLength == nil)
  }

  @Test func continueSavesExperienceAndBreak() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      StartingPointModel(profile: TrainingProfile(goal: .hybrid))
    }
    model.onContinue = { _ in }

    model.experienceTapped(.experienced)
    model.returningToggled(true)
    model.breakLengthTapped(.sixToTwentyFourMonths)
    await model.continueButtonTapped()

    expectNoDifference(
      saved.value,
      TrainingProfile(goal: .hybrid, experience: .experienced, breakLength: .sixToTwentyFourMonths)
    )
  }
}

@MainActor
struct ScheduleModelTests {
  @Test func mismatchedPreferredDaysBlockContinue() {
    let model = ScheduleModel(profile: .empty)
    model.daysPerWeekTapped(4)
    model.dayTapped(.monday)
    #expect(model.hasDayMismatch)
    #expect(!model.canContinue)
    for day in [Weekday.tuesday, .thursday, .saturday] { model.dayTapped(day) }
    #expect(!model.hasDayMismatch)
    #expect(model.canContinue)
  }

  @Test func continueSavesSchedule() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      ScheduleModel(profile: .empty)
    }
    model.onContinue = { _ in }

    model.daysPerWeekTapped(5)
    model.sessionLengthTapped(45)
    await model.continueButtonTapped()

    #expect(saved.value?.schedule == TrainingSchedule(daysPerWeek: 5, sessionMinutes: 45))
  }
}

@MainActor
struct LimitationsModelTests {
  @Test func noneClearsAreas() {
    let model = LimitationsModel(profile: .empty)
    model.areaTapped(.knee)
    model.areaTapped(.wrist)
    model.noneTapped()
    #expect(model.limitations.hasNone)
  }

  @Test func shoulderCanBeLimitedOverheadOnly() {
    let model = LimitationsModel(profile: .empty)
    model.areaTapped(.shoulder)
    #expect(!model.limitations.shoulderOverheadOnly)
    model.shoulderLimitTapped(overheadOnly: true)
    #expect(model.limitations == Limitations(areas: [.shoulder], shoulderOverheadOnly: true))
  }

  @Test func continueSavesAreasAndTrimmedNotes() async {
    let saved = LockIsolated<TrainingProfile?>(nil)
    let model = withDependencies {
      $0.userClient.saveTrainingProfile = { saved.setValue($0) }
    } operation: {
      LimitationsModel(profile: .empty)
    }
    model.onContinue = { _ in }

    model.areaTapped(.lowerBack)
    model.limitations.notes = "  Old disc issue \n"
    await model.continueButtonTapped()

    expectNoDifference(saved.value?.limitations, Limitations(areas: [.lowerBack], notes: "Old disc issue"))
  }
}

@MainActor
struct IntroAndWelcomeTests {
  @Test func introContinueTurnsPageThenFinishes() {
    let finished = LockIsolated(false)
    let model = IntroModel()
    model.onContinue = { finished.setValue(true) }

    model.continueButtonTapped()
    #expect(model.page == .longRun)
    #expect(!finished.value)

    model.continueButtonTapped()
    #expect(finished.value)
  }

  @Test func welcomeGetStartedFires() {
    let fired = LockIsolated(false)
    let model = WelcomeModel()
    model.onGetStarted = { fired.setValue(true) }
    model.getStartedButtonTapped()
    #expect(fired.value)
  }
}
