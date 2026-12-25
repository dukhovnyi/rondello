import Dependencies
import Foundation
import GymClient
import IssueReporting
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation
import UserClient

/// The Plan tab: a calendar and, under it, what was done and what is planned.
///
/// Planned days are only marks: nothing is stored for them, and a day that passed without a start disappears.
@Observable
public final class PlanModel: HashableObject {
  /// How far ahead days are marked, after the current week.
  static let weeksAhead = 4

  /// Start of today; `nil` until the first load.
  public private(set) var today: Date?
  /// From the first session, or this week, to `weeksAhead`. Oldest first.
  public private(set) var weeks: [PlanWeek] = []
  public private(set) var trainingProfile = TrainingProfile.empty
  public private(set) var loadFailed = false
  public private(set) var selectedDay: Date?
  public private(set) var scrollRequest: PlanScrollRequest?
  /// The week the calendar shows; swiping changes it.
  public var visibleWeekID: PlanWeek.ID?

  public var onProfile: () -> Void = unimplemented("PlanModel.onProfile")
  public var onWorkout: (_ workout: Workout, _ isActive: Bool) -> Void = unimplemented("PlanModel.onWorkout")
  public var onChooseDays: (TrainingProfile) -> Void = unimplemented("PlanModel.onChooseDays")

  @ObservationIgnored @Dependency(\.date.now) private var now
  @ObservationIgnored @Dependency(\.calendar) private var calendar
  @ObservationIgnored @Dependency(\.planClient) private var planClient
  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  public init() {}

  public var isLoaded: Bool { today != nil }
  public var visibleWeek: PlanWeek? { weeks.first { $0.id == visibleWeekID } }
  /// With "any days" only today can be marked.
  public var hasChosenDays: Bool { !trainingProfile.schedule.preferredDays.isEmpty }
  /// The entry of the selected day, or the closest one to it.
  public var selectedEntryID: PlanEntry.ID? { selectedDay.flatMap(closestEntry)?.id }

  /// Runs whenever the screen appears or the app becomes active.
  public func refresh() async {
    let now = now
    let today = calendar.startOfDay(for: now)
    do {
      let profile = try await userClient.fetchTrainingProfile()
      let gym = try await gymClient.defaultGym(planned: userClient.fetchUser()?.homeGymID)
      let workouts = try await planClient.workouts()
      let started = workouts.reversed().map {
        PlanEntry.started(
          $0,
          isActive: $0.isActive(at: now, calendar: calendar),
          day: calendar.startOfDay(for: $0.startedAt)
        )
      }
      let starts = weekStarts(from: min(started.first?.day ?? today, today), to: today)
      let days = plannedDays(in: starts, today: today, schedule: profile.schedule, started: started)
      let planned = try await plannedEntries(on: days, now: now, profile: profile, gym: gym)
      show(started + planned, weekStarts: starts, today: today, profile: profile)
    } catch is CancellationError {
      return
    } catch {
      logger.error("Loading the plan failed: \(error)", category: .persistence)
      loadFailed = true
    }
  }

  public func retryButtonTapped() async {
    loadFailed = false
    await refresh()
  }

  public func dayTapped(_ day: Date) {
    selectedDay = day
    scrollToSelection(isAnimated: true)
  }

  public func entryTapped(_ entry: PlanEntry) {
    guard entry.canBeOpened, case let .started(workout, isActive) = entry.content else { return }
    onWorkout(workout, isActive)
  }

  public func profileButtonTapped() {
    onProfile()
  }

  public func chooseDaysButtonTapped() {
    onChooseDays(trainingProfile)
  }

  /// Entries of one day, for its mark in the calendar.
  func entries(on day: Date) -> [PlanEntry] {
    weeks.first { $0.days.contains(day) }?.entries.filter { $0.day == day } ?? []
  }

  // MARK: Private

  private func show(_ entries: [PlanEntry], weekStarts: [Date], today: Date, profile: TrainingProfile) {
    let thisWeek = weekStart(of: today)
    trainingProfile = profile
    weeks = weekStarts.map { start in
      let days = (0..<7).map { self.day($0, after: start) }
      return PlanWeek(
        days: days,
        offset: calendar.dateComponents([.weekOfYear], from: thisWeek, to: start).weekOfYear ?? 0,
        entries: entries.filter { days.contains($0.day) }
      )
    }
    loadFailed = false
    // Coming back must not lose the user's place, except on another day.
    guard self.today != today else { return }
    self.today = today
    selectedDay = today
    visibleWeekID = thisWeek
    scrollToSelection(isAnimated: false)
  }

  private func scrollToSelection(isAnimated: Bool) {
    guard let selectedEntryID else { return }
    scrollRequest = PlanScrollRequest(
      entryID: selectedEntryID, number: (scrollRequest?.number ?? 0) + 1, isAnimated: isAnimated
    )
  }

  /// Of two equally close entries, the later one: what comes next matters more.
  private func closestEntry(to day: Date) -> PlanEntry? {
    weeks.flatMap(\.entries).min {
      let (left, right) = (distance(from: day, to: $0), distance(from: day, to: $1))
      return abs(left) == abs(right) ? left > right : abs(left) < abs(right)
    }
  }

  private func distance(from day: Date, to entry: PlanEntry) -> Int {
    calendar.dateComponents([.day], from: day, to: entry.day).day ?? 0
  }

  private func weekStarts(from first: Date, to today: Date) -> [Date] {
    let end = day(7 * Self.weeksAhead, after: weekStart(of: today))
    var starts = [weekStart(of: first)]
    while let last = starts.last, last < end { starts.append(day(7, after: last)) }
    return starts
  }

  private func plannedDays(
    in weekStarts: [Date],
    today: Date,
    schedule: TrainingSchedule,
    started: [PlanEntry]
  ) -> [Date] {
    let isTodayUsed = started.contains { $0.day == today }
    guard !schedule.preferredDays.isEmpty else { return isTodayUsed ? [] : [today] }
    return weekStarts
      .flatMap { start in (0..<7).map { day($0, after: start) } }
      .filter {
        ($0 > today || ($0 == today && !isTodayUsed))
          && schedule.preferredDays.contains(Weekday($0, calendar: calendar))
      }
  }

  private func plannedEntries(
    on days: [Date],
    now: Date,
    profile: TrainingProfile,
    gym: Gym?
  ) async throws -> [PlanEntry] {
    guard let gym, !days.isEmpty else { return days.map { .planned(.planned(nil), day: $0) } }
    // Today's session starts from now, not from midnight: the last one may have been late yesterday.
    let sessions = try await planClient.forecast(profile, gym, days.map { max($0, now) })
    return zip(days, sessions).map { day, session in
      .planned(session.map { .planned($0) } ?? .restAdvised, day: day)
    }
  }

  private func weekStart(of date: Date) -> Date {
    calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
  }

  /// By the calendar, not by 24 hours: the clocks change twice a year.
  private func day(_ offset: Int, after date: Date) -> Date {
    calendar.date(byAdding: .day, value: offset, to: date) ?? date
  }
}
