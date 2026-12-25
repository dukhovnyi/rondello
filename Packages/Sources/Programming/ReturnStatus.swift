import Foundation
import Models

/// Whether the user is coming back after a break, and which return week they are in.
struct ReturnStatus {
  var week: ReturnModeRules.Week
  /// Return workouts already done since the break.
  var completed: Int
  var reachedWeeklyLimit: Bool

  private static let day: TimeInterval = 86_400

  /// `nil` when the usual training applies.
  init?(rules: ReturnModeRules, profile: TrainingProfile, history: [Workout], now: Date) {
    let trainings = history.filter { $0.plan != nil }.sorted { $0.startedAt > $1.startedAt }

    // Workouts since the last long gap, newest first.
    var sinceBreak: [Workout] = []
    var gap: TimeInterval?
    var later = now
    for workout in trainings {
      let distance = later.timeIntervalSince(workout.startedAt)
      if distance >= rules.breakDays * Self.day {
        gap = distance
        break
      }
      sinceBreak.append(workout)
      later = workout.startedAt
    }

    let weekCount: Int
    if let gap {
      weekCount = gap < rules.longBreakDays * Self.day ? rules.shortBreakWeeks : rules.weeks.count
    } else if profile.isReturnMode {
      weekCount = rules.weeks.count
    } else {
      return nil
    }

    // A week counts once its sessions are done, so a missed week simply repeats.
    let done = sinceBreak.filter { $0.plan?.mode == .returning }.count
    var remaining = done
    for week in rules.weeks.prefix(weekCount) {
      let sessions = min(profile.schedule.daysPerWeek, week.maxSessionsPerWeek ?? .max)
      if remaining < sessions {
        self.week = week
        completed = done
        // Half a day short of a week, so training at the same hour next week is not refused.
        let recent = sinceBreak.filter { now.timeIntervalSince($0.startedAt) < 6.5 * Self.day }.count
        reachedWeeklyLimit = recent >= (week.maxSessionsPerWeek ?? .max)
        return
      }
      remaining -= sessions
    }
    return nil
  }
}
