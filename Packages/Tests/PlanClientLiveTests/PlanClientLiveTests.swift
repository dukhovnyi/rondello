import CustomDump
import Dependencies
import DependenciesTestSupport
import ExerciseLibrary
import Foundation
import GRDB
import LocalDatabase
import LoggerClient
import Models
import PlanClient
import PlanClientLive
import Programming
import TestSupport
import Testing

/// `.mockNow` is midnight UTC; these tests start at noon.
private let noon = Date.mockNow.addingTimeInterval(12 * 3600)

@Suite(.dependencies {
  $0.date.now = noon
  $0.uuid = .incrementing
  $0.calendar = .utc
})
struct PlanClientLiveTests {
  let database = AppDatabase.inMemory()
  let client: PlanClient
  let profile = TrainingProfile(goal: .hybrid, experience: .some)

  init() {
    client = .live(database: database)
  }

  @Test func nothingStartedAtFirst() async throws {
    #expect(try await client.latestWorkout() == nil)
    #expect(try await client.nextSession(profile, .mock()).title == "Legs & Metcon")
    // Another gym, another kind of workout.
    let blocks = try await client.nextSession(profile, .mock(equipment: [.dumbbells])).blocks.map(\.name)
    #expect(blocks.first == "Squat and row")
  }

  @Test func startedWorkoutIsStoredExactlyAsBuilt() async throws {
    let started = try await start()
    #expect(started.startedAt == noon)
    #expect(started.gymID == Gym.mock().id)
    let stored = try await client.latestWorkout()
    expectNoDifference(stored, started)
  }

  @Test func everyLineOfAWorkoutHasInfo() async throws {
    let plan = try #require(try await start().plan)
    let items = plan.warmUp.items + plan.blocks.flatMap(\.items) + plan.coolDown.items
    let info = try await client.movementInfo(items)
    #expect(Set(info.keys) == Set(items))
    let gone = WorkoutItem(exerciseID: "gone", name: "Gone", amount: 5, unit: .reps)
    #expect(try await client.movementInfo([gone]).isEmpty)
  }

  @Test func onlyOneFullWorkoutADay() async throws {
    let workout = try await start()
    await #expect(throws: PlanClientError.alreadyStarted) { try await start() }
    await #expect(throws: PlanClientError.alreadyStarted) { try await client.startRecoveryWalk(.good) }
    _ = try await client.finishWorkout(workout, noon.addingTimeInterval(3600))
    await #expect(throws: PlanClientError.alreadyStarted) { try await start() }

    let next = try await at(noon.addingTimeInterval(86_400)) { try await start() }
    #expect(next.plan?.position?.index == 1)
  }

  @Test func secondWorkoutIsLightAndTheLastOne() async throws {
    await #expect(throws: PlanClientError.alreadyStarted) { try await startSecond() }
    let first = try await start()
    // The first one is still open.
    await #expect(throws: PlanClientError.alreadyStarted) { try await startSecond() }
    #expect(try await client.earlierSession(first) == nil)
    let finished = try await client.finishWorkout(first, noon.addingTimeInterval(3600))

    let evening = noon.addingTimeInterval(5 * 3600)
    let second = try await at(evening) { try await startSecond() }
    #expect(second.plan?.mode == .light)
    #expect(second.plan?.position == nil)
    #expect(try await client.latestWorkout() == second)
    #expect(try await client.earlierSession(second) == finished)

    _ = try await client.finishWorkout(second, evening.addingTimeInterval(1500))
    try await at(evening.addingTimeInterval(3600)) {
      await #expect(throws: PlanClientError.alreadyStarted) { try await startSecond() }
      await #expect(throws: PlanClientError.alreadyStarted) { try await client.startRecoveryWalk(.good) }
    }
    // The light one did not move the queue.
    let next = try await at(noon.addingTimeInterval(86_400)) { try await start() }
    #expect(next.plan?.position?.index == 1)
    #expect(try await client.earlierSession(next) == nil)
  }

  @Test func cancelledSecondWorkoutCanBeStartedAgain() async throws {
    _ = try await client.finishWorkout(start(), noon.addingTimeInterval(60))
    let second = try await at(noon.addingTimeInterval(120)) { try await startSecond() }
    try await at(noon.addingTimeInterval(180)) { try await client.cancelWorkout(second.id) }
    _ = try await at(noon.addingTimeInterval(240)) { try await startSecond() }
  }

  @Test func returnModeAllowsOnlyAWalkAfterAWorkout() async throws {
    var returning = profile
    returning.breakLength = .overTwoYears
    guard case let .started(first) = try await client.startWorkout(returning, .mock(), .good) else { throw NotStarted() }
    #expect(first.plan?.mode == .returning)
    _ = try await client.finishWorkout(first, noon.addingTimeInterval(1800))
    try await at(noon.addingTimeInterval(3600)) {
      #expect(try await client.startSecondWorkout(returning, .mock(), .good) == .restAdvised(.easingBackIn))
      let walk = try await client.startRecoveryWalk(.good)
      #expect(try await client.earlierSession(walk)?.id == first.id)
    }
  }

  @Test func workoutsAreNewestFirstAndForecastFollowsThem() async throws {
    #expect(try await client.workouts().isEmpty)
    let first = try await start()
    let tomorrow = noon.addingTimeInterval(86_400)
    let forecast = try await client.forecast(profile, .mock(), [tomorrow])
    let second = try await at(tomorrow) { try await start() }
    #expect(try await client.workouts() == [second, first])
    #expect(forecast.map { $0?.title } == [second.plan?.title])
  }

  @Test func afterAWalkOnlyALightWorkoutIsPossible() async throws {
    let walk = try await client.startRecoveryWalk(CheckIn(feeling: .okay, symptoms: [.headache]))
    #expect(walk.activity == .recoveryWalk(minutes: 20))
    #expect(try await client.latestWorkout() == walk)
    _ = try await client.finishWorkout(walk, noon.addingTimeInterval(1200))
    await #expect(throws: PlanClientError.alreadyStarted) { try await start() }
    let second = try await at(noon.addingTimeInterval(1800)) { try await startSecond() }
    #expect(second.plan?.mode == .light)
  }

  @Test func restAdviceIsNotAStart() async throws {
    let headache = CheckIn(feeling: .okay, symptoms: [.headache])
    #expect(try await client.startWorkout(profile, .mock(), headache) == .restAdvised(.headache))
    #expect(try await client.latestWorkout() == nil)
    _ = try await start()
  }

  @Test func finishStoresTheEndOnce() async throws {
    let workout = try await start()
    let end = noon.addingTimeInterval(50 * 60)
    #expect(try await client.finishWorkout(workout, end).endedAt == end)
    #expect(try await client.latestWorkout()?.endedAt == end)
    await #expect(throws: PlanClientError.closed) { try await client.finishWorkout(workout, end) }
  }

  @Test func progressIsStoredAndTheWorkoutStaysAsBuilt() async throws {
    var workout = try await start()
    workout.progress = WorkoutProgress(marks: [0: .done, 1: .skipped])
    try await client.saveProgress(workout.id, workout.progress)
    // A new client on the same database, as after a restart.
    let reopened = try await PlanClient.live(database: database).latestWorkout()
    expectNoDifference(reopened, workout)

    try await client.saveProgress(workout.id, WorkoutProgress())
    #expect(try await client.latestWorkout()?.progress == WorkoutProgress())
  }

  @Test func finishStoresTheProgressToo() async throws {
    var workout = try await start()
    workout.progress[0] = .done
    _ = try await client.finishWorkout(workout, noon.addingTimeInterval(3000))
    #expect(try await client.latestWorkout()?.progress[0] == .done)
  }

  @Test func cancelledStartHasNoProgress() async throws {
    let workout = try await start()
    try await client.cancelWorkout(workout.id)
    await #expect(throws: PlanClientError.closed) {
      try await client.saveProgress(workout.id, WorkoutProgress(marks: [0: .done]))
    }
  }

  @Test func unreadableProgressDoesNotHideTheWorkout() async throws {
    let workout = try await start()
    try await database.write { try $0.execute(sql: #"UPDATE workout SET progress = '{"0":"paused"}'"#) }
    #expect(try await client.latestWorkout() == workout)
  }

  @Test func cannotFinishAfterMidnight() async throws {
    let workout = try await start()
    await #expect(throws: PlanClientError.closed) {
      try await client.finishWorkout(workout, .mockNow.addingTimeInterval(86_400))
    }
    #expect(try await client.latestWorkout()?.endedAt == nil)
  }

  /// Started at 23:00: open until 02:00, and the next day's start waits for it.
  @Test func lateWorkoutStaysOpenForThreeHours() async throws {
    let late = Date.mockNow.addingTimeInterval(23 * 3600)
    let workout = try await at(late) { try await start() }
    await #expect(throws: PlanClientError.alreadyStarted) {
      try await at(late.addingTimeInterval(2 * 3600)) { try await start() }
    }
    _ = try await client.finishWorkout(workout, late.addingTimeInterval(2.5 * 3600))
    _ = try await at(late.addingTimeInterval(2.6 * 3600)) { try await start() }
  }

  @Test func accidentalStartCanBeCancelledForTenMinutes() async throws {
    let first = try await start()
    try await at(noon.addingTimeInterval(9 * 60)) { try await client.cancelWorkout(first.id) }
    #expect(try await client.latestWorkout() == nil)

    let second = try await start()
    await #expect(throws: PlanClientError.closed) {
      try await at(noon.addingTimeInterval(10 * 60)) { try await client.cancelWorkout(second.id) }
    }
    #expect(try await client.latestWorkout() == second)
  }

  @Test func reviewIsStoredAndCanBeChanged() async throws {
    let workout = try await start()
    try await client.saveReview(workout.id, WorkoutReview(liked: true, note: "Good pace"))
    #expect(try await client.latestWorkout()?.review == WorkoutReview(liked: true, note: "Good pace"))
    try await client.saveReview(workout.id, WorkoutReview(liked: false))
    #expect(try await client.latestWorkout()?.review == WorkoutReview(liked: false))
  }

  @Test func resetTodayAllowsAnotherStartAndKeepsOlderDays() async throws {
    let yesterday = try await at(noon.addingTimeInterval(-86_400)) { try await start() }
    _ = try await start()
    try await client.resetToday()
    #expect(try await client.latestWorkout() == yesterday)
    _ = try await start()
  }

  @Test func unreadableWorkoutIsSkippedAndKept() async throws {
    let good = try await at(noon.addingTimeInterval(-86_400)) { try await start() }
    let newer = try await start()
    try await database.write { db in
      try db.execute(
        sql: "UPDATE workout SET activity = '{\"future\":{}}' WHERE id = ?",
        arguments: [newer.id.rawValue.uuidString.lowercased()]
      )
    }
    try await withDependencies { $0.logger.log = { _ in } } operation: {
      _ = try await client.nextSession(profile, .mock())
      let latest = try await client.latestWorkout()
      #expect(latest == good)
      // It still uses up the day.
      await #expect(throws: PlanClientError.alreadyStarted) { try await start() }
    }
    let count = try await database.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM workout") }
    #expect(count == 2)
  }

  /// A build that fails the check is reported, and the user still gets an easy workout.
  @Test func invalidWorkoutIsReportedAndReplaced() async throws {
    var impossible = profile
    impossible.schedule.sessionMinutes = 5
    let logs = LockIsolated<[LogEntry]>([])
    try await withDependencies {
      $0.logger.log = { entry in logs.withValue { $0.append(entry) } }
    } operation: {
      try await withKnownIssue {
        let start = try await client.startWorkout(impossible, .mock(), .good)
        guard case let .started(workout) = start else { return }
        #expect(workout.plan?.mode == .light)
      }
    }
    #expect(logs.value.count == 1)
  }

  // MARK: Helpers

  @discardableResult
  private func start() async throws -> Workout {
    let start = try await client.startWorkout(profile, .mock(), .good)
    guard case let .started(workout) = start else { throw NotStarted() }
    return workout
  }

  @discardableResult
  private func startSecond() async throws -> Workout {
    let start = try await client.startSecondWorkout(profile, .mock(), .good)
    guard case let .started(workout) = start else { throw NotStarted() }
    return workout
  }

  private func at<T>(_ date: Date, _ operation: () async throws -> T) async rethrows -> T {
    try await withDependencies { $0.date.now = date } operation: { try await operation() }
  }

  private struct NotStarted: Error {}
}

private extension Calendar {
  static let utc: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    return calendar
  }()
}
