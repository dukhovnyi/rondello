import Dependencies
import DependenciesTestSupport
import Foundation
import GymClient
import LoggerClient
import Models
import PlanClient
@testable import PlanFeature
import TestSupport
import Testing
import UserClient

private func day(_ day: Int, hour: Int = 0) -> Date {
  Calendar.monday.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
}

/// "Now" is noon on Wednesday 16 December 2026. The profile trains on Mon, Tue, Thu and Sat.
@MainActor
@Suite(.dependencies {
  $0.date.now = day(16, hour: 12)
  $0.calendar = .monday
  $0.gymClient.lastChosenGymID = { Gym.mock().id }
  $0.gymClient.fetchGym = { _ in .mock() }
  $0.userClient.fetchUser = { .mock }
})
struct PlanModelTests {
  private func plan(_ workouts: [Workout] = [], profile: TrainingProfile = .mock, now: Date? = nil) async -> PlanModel {
    let model = PlanModel()
    await refresh(model, workouts: workouts, profile: profile, now: now)
    return model
  }

  /// The suite's values win at call time, so every refresh sets its own.
  private func refresh(
    _ model: PlanModel, workouts: [Workout] = [], profile: TrainingProfile = .mock, now: Date? = nil
  ) async {
    await withDependencies {
      if let now { $0.date.now = now }
      $0.userClient.fetchTrainingProfile = { profile }
      $0.planClient.workouts = { workouts }
      $0.planClient.forecast = { _, _, dates in dates.map { _ in .mock } }
    } operation: {
      await model.refresh()
    }
  }

  private func workout(_ id: Int, on date: Date, finished: Bool = true) -> Workout {
    .mock(id: UUID(id), startedAt: date, endedAt: finished ? date.addingTimeInterval(3600) : nil)
  }

  @Test func marksOnlyComingTrainingDays() async {
    let model = await plan()
    #expect(model.weeks.map(\.offset) == [0, 1, 2, 3, 4])
    // Monday and Tuesday passed without a start: nothing is missed, nothing is shown.
    #expect(model.weeks[0].entries.map(\.day) == [day(17), day(19)])
    #expect(model.weeks[1].entries.map(\.day) == [day(21), day(22), day(24), day(26)])
  }

  @Test func opensOnTodayAndTheClosestSession() async {
    let model = await plan()
    #expect(model.selectedDay == day(16))
    #expect(model.visibleWeekID == day(14))
    #expect(model.selectedEntryID == .planned(day(17)))
    #expect(model.scrollRequest == PlanScrollRequest(entryID: .planned(day(17)), number: 1, isAnimated: false))
  }

  @Test func historyExtendsTheCalendarBack() async {
    let old = workout(1, on: day(2, hour: 18))
    let model = await plan([workout(2, on: day(14, hour: 18), finished: false), old])
    #expect(model.weeks.map(\.offset) == [-2, -1, 0, 1, 2, 3, 4])
    #expect(model.weeks[0].entries == [.started(old, isActive: false, day: day(2))])
    #expect(model.weeks[1].entries.isEmpty)
    #expect(model.weeks[2].entries.map(\.day) == [day(14), day(17), day(19)])
  }

  @Test func startedTodayReplacesThePlannedDay() async {
    let active = workout(1, on: day(17, hour: 11), finished: false)
    let model = await plan([active], now: day(17, hour: 12))
    #expect(model.entries(on: day(17)) == [.started(active, isActive: true, day: day(17))])
  }

  @Test(arguments: [
    (24, 24),  // a session on that day
    (23, 24),  // one day to each side: the coming one
    (25, 26),
    (20, 21),
    (14, 17),  // nothing before it
  ])
  func tappingADayScrollsToTheClosestSession(tapped: Int, expected: Int) async {
    let model = await plan()
    model.dayTapped(day(tapped))
    #expect(model.selectedDay == day(tapped))
    #expect(model.scrollRequest?.entryID == .planned(day(expected)))
    #expect(model.scrollRequest?.isAnimated == true)
  }

  @Test func aPastSessionCanBeTheClosest() async {
    let done = workout(1, on: day(8, hour: 18))
    let model = await plan([done])
    model.dayTapped(day(10))
    #expect(model.selectedEntryID == .workout(done.id))
  }

  @Test func aSecondTapScrollsAgain() async {
    let model = await plan()
    model.dayTapped(day(24))
    let first = model.scrollRequest
    model.dayTapped(day(24))
    #expect(model.scrollRequest != first)
    #expect(model.scrollRequest?.entryID == first?.entryID)
  }

  @Test func refreshKeepsThePlaceUntilTheNextDay() async {
    let model = await plan()
    model.dayTapped(day(24))
    model.visibleWeekID = day(21)
    let request = model.scrollRequest
    await refresh(model, now: day(16, hour: 20))
    #expect(model.selectedDay == day(24))
    #expect(model.visibleWeekID == day(21))
    #expect(model.scrollRequest == request)

    await refresh(model, now: day(17, hour: 8))
    #expect(model.selectedDay == day(17))
    #expect(model.visibleWeekID == day(14))
    #expect(model.scrollRequest != request)
  }

  @Test func onlyStartedWorkoutsCanBeOpened() async throws {
    let done = workout(1, on: day(14, hour: 18))
    let walk = Workout.mock(id: UUID(2), activity: .recoveryWalk(minutes: 20), startedAt: day(15, hour: 9))
    let active = workout(3, on: day(16, hour: 11), finished: false)
    let model = await plan([active, walk, done])
    var opened: [Workout] = []
    var states: [Bool] = []
    model.onWorkout = { opened.append($0); states.append($1) }
    model.weeks.flatMap(\.entries).forEach(model.entryTapped)
    #expect(opened == [done, active])
    #expect(states == [false, true])
  }

  @Test func anyDaysMarksOnlyToday() async {
    var profile = TrainingProfile.mock
    profile.schedule.preferredDays = []
    let model = await plan(profile: profile)
    #expect(!model.hasChosenDays)
    #expect(model.weeks.flatMap(\.entries).map(\.day) == [day(16)])
    let trained = await plan([workout(1, on: day(16, hour: 9))], profile: profile)
    #expect(trained.weeks.flatMap(\.entries).map(\.id) == [.workout(Workout.ID(UUID(1)))])
  }

  @Test func restWeeksAndNoGymAreShownAsSuch() async {
    await withDependencies {
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.planClient.workouts = { [] }
      $0.planClient.forecast = { _, _, dates in dates.indices.map { $0 == 0 ? .mock : nil } }
    } operation: {
      let model = PlanModel()
      await model.refresh()
      #expect(model.weeks[0].entries.map(\.content) == [.planned(.mock), .restAdvised])
    }
    await withDependencies {
      $0.userClient.fetchTrainingProfile = { .mock }
      $0.planClient.workouts = { [] }
      $0.gymClient.fetchGym = { _ in nil }
      $0.gymClient.fetchGyms = { [] }
    } operation: {
      let model = PlanModel()
      await model.refresh()
      #expect(model.weeks[0].entries.map(\.content) == [.planned(nil), .planned(nil)])
    }
  }

  @Test func failedLoadCanBeRetried() async {
    struct Failure: Error {}
    let fails = LockIsolated(true)
    await withDependencies {
      $0.logger.log = { _ in }
      $0.userClient.fetchTrainingProfile = { if fails.value { throw Failure() } else { .mock } }
      $0.planClient.workouts = { [] }
      $0.planClient.forecast = { _, _, dates in dates.map { _ in .mock } }
    } operation: {
      let model = PlanModel()
      await model.refresh()
      #expect(model.loadFailed && !model.isLoaded)
      fails.setValue(false)
      await model.retryButtonTapped()
      #expect(!model.loadFailed && model.isLoaded)
    }
  }
}

private extension Calendar {
  /// Weeks start on Monday whatever the machine's region is.
  static let monday: Calendar = {
    var calendar = Calendar.utc
    calendar.firstWeekday = 2
    return calendar
  }()
}
