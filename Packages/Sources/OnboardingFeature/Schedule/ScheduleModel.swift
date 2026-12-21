import IssueReporting
import Models
import Observation
import SwiftUINavigation

@Observable
public final class ScheduleModel: HashableObject {
  public var schedule: TrainingSchedule
  public var alert: AlertState<SaveFailedAlertAction>?
  public private(set) var isSaving = false
  public var onContinue: (TrainingProfile) async -> Void = unimplemented("ScheduleModel.onContinue")

  @ObservationIgnored private let saver = ProfileStepSaver()
  private let profile: TrainingProfile

  public init(profile: TrainingProfile) {
    self.profile = profile
    self.schedule = profile.schedule
  }

  public var canContinue: Bool { schedule.isValid && !isSaving }

  /// Preferred days are picked but do not match the days per week.
  public var hasDayMismatch: Bool {
    !schedule.preferredDays.isEmpty && schedule.preferredDays.count != schedule.daysPerWeek
  }

  public func daysPerWeekTapped(_ days: Int) {
    schedule.daysPerWeek = days
  }

  public func sessionLengthTapped(_ minutes: Int) {
    schedule.sessionMinutes = minutes
  }

  public func dayTapped(_ day: Weekday) {
    schedule.toggle(day)
  }

  public func continueButtonTapped() async {
    guard canContinue else { return }
    isSaving = true
    defer { isSaving = false }
    var updated = profile
    updated.schedule = schedule
    guard await saver.save(updated, step: .schedule) else {
      alert = .saveFailed
      return
    }
    await onContinue(updated)
  }

  public func alertButtonTapped(_ action: SaveFailedAlertAction?) async {
    alert = nil
    if action == .retry { await continueButtonTapped() }
  }
}
