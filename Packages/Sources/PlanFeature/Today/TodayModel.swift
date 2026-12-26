import CasePaths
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

/// Today: the date, the gym the user trains at, and what to do next.
@Observable
public final class TodayModel: HashableObject {
  /// What fills the screen under the header.
  @CasePathable
  public enum Content: Equatable {
    case loading
    case failed
    /// Figma `11b`: the user skipped the gym step.
    case noGym(TrainingProfile)
    /// Figma `11d`: nothing started today. `previous` closed on its own without Finish (`11k`).
    case ready(SessionPreview, previous: Workout?)
    /// Figma `11h`, `11m`: a workout or a walk is going on.
    case active(Workout)
    /// Figma `11p`, `11s`: today's latest session is over. `TodayModel.earlierSession` is the one before it.
    case done(Workout)
  }

  @CasePathable @dynamicMemberLookup
  public enum Destination: Hashable {
    case checkIn(CheckInModel)
    case finish(FinishWorkoutModel)
    case part(WorkoutPartModel)
  }

  /// `nil` until the screen appears.
  public private(set) var date: Date?
  public private(set) var gym: Gym?
  public private(set) var trainingProfile = TrainingProfile.empty
  /// False until the first load succeeds: a failed load must not look like "no gym yet".
  public private(set) var isLoaded = false
  private var loadFailed = false
  public private(set) var isSaving = false
  public private(set) var nextSession: SessionPreview?
  /// The most recent started session, of any day.
  public private(set) var latestWorkout: Workout?
  /// The first session of the day, when `latestWorkout` is the second.
  public private(set) var earlierSession: Workout?
  /// What the device has stored. Differs from `latestWorkout` until a tap is saved.
  private var savedProgress = WorkoutProgress()
  private var isSavingProgress = false
  /// The last save failed. The marks stay on screen and are saved with the next tap, retry or Finish.
  public private(set) var progressSaveFailed = false
  /// Exists while today's workout can be rated.
  public private(set) var review: WorkoutReviewModel?
  public var destination: Destination?
  public var alert: AlertState<TodayAlertAction>?

  public var onProfile: () -> Void = unimplemented("TodayModel.onProfile")
  /// Asks to choose a gym; passes the current one and the one the plan is built for.
  public var onChooseGym: (_ selected: Gym.ID?, _ planned: Gym.ID?) -> Void =
    unimplemented("TodayModel.onChooseGym")
  public var onWorkout: (Workout) -> Void = unimplemented("TodayModel.onWorkout")
  public var onAddGym: () -> Void = unimplemented("TodayModel.onAddGym")
  public var onBaselineTests: (TrainingProfile) -> Void = unimplemented("TodayModel.onBaselineTests")

  @ObservationIgnored @Dependency(\.date.now) private var now
  @ObservationIgnored @Dependency(\.calendar) private var calendar
  @ObservationIgnored @Dependency(\.planClient) private var planClient
  @ObservationIgnored @Dependency(\.gymClient) private var gymClient
  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.uuid) private var uuid
  @ObservationIgnored @Dependency(\.logger) private var logger

  private var plannedGymID: Gym.ID?

  public init() {}

  public var content: Content {
    guard isLoaded else { return loadFailed ? .failed : .loading }
    if let latestWorkout, let date {
      if latestWorkout.isActive(at: date, calendar: calendar) { return .active(latestWorkout) }
      if calendar.isDate(latestWorkout.startedAt, inSameDayAs: date) { return .done(latestWorkout) }
    }
    guard gym != nil else { return .noGym(trainingProfile) }
    guard let nextSession else { return .loading }
    return .ready(nextSession, previous: latestWorkout.flatMap { $0.endedAt == nil ? $0 : nil })
  }

  /// The gym only matters before a start: a started workout is never rebuilt.
  public var showsGymSwitcher: Bool {
    guard isLoaded else { return false }
    switch content {
    case .noGym, .ready: return true
    case .done: return canTrainAgain
    case .loading, .failed, .active: return false
    }
  }

  /// After the first session of the day; there is no third one.
  public var canTrainAgain: Bool { content.is(\.done) && earlierSession == nil && gym != nil }

  /// Return mode builds one workout a day, so only a walk is offered. The engine checks this too.
  private var isEasingBackIn: Bool {
    latestWorkout?.plan?.mode == .returning || nextSession?.mode == .returning
  }

  public var canCancelStart: Bool {
    guard let latestWorkout, let date else { return false }
    return latestWorkout.canCancel(at: date)
  }

  /// Also shown above the tab bar while another tab is open.
  public var activeWorkout: Workout? {
    guard case let .active(workout) = content else { return nil }
    return workout
  }

  public var isWorkoutActive: Bool { activeWorkout != nil }

  /// Runs whenever the screen appears or the app becomes active, so the date is never yesterday's.
  public func refresh() async {
    date = now
    let progressBefore = latestWorkout?.progress
    do {
      plannedGymID = try await userClient.fetchUser()?.homeGymID
      trainingProfile = try await userClient.fetchTrainingProfile()
      gym = try await gymClient.defaultGym(planned: plannedGymID)
      if let gym { nextSession = try await planClient.nextSession(trainingProfile, gym) }
      let latest = try await planClient.latestWorkout()
      let earlier: Workout? =
        if let latest, let date, latest.isActive(at: date, calendar: calendar)
          || calendar.isDate(latest.startedAt, inSameDayAs: date) {
          try await planClient.earlierSession(latest)
        } else { nil }
      isLoaded = true
      loadFailed = false
      show(latest, earlier: earlier, progressBefore: progressBefore)
    } catch is CancellationError {
      return
    } catch {
      logger.error("Loading Today failed: \(error)", category: .persistence)
      loadFailed = true
    }
  }

  public func retryButtonTapped() async {
    loadFailed = false
    await refresh()
  }

  public func profileButtonTapped() {
    onProfile()
  }

  /// With no gym there is nothing to choose from, so it goes straight to adding one.
  public func gymButtonTapped() {
    guard let gym else { return onAddGym() }
    onChooseGym(gym.id, plannedGymID)
  }

  public func addGymButtonTapped() {
    onAddGym()
  }

  /// "No gym? Use bodyweight & running".
  public func withoutGymButtonTapped() async {
    guard gym == nil, !isSaving else { return }
    isSaving = true
    defer { isSaving = false }
    do {
      let saved = try await gymClient.saveGym(.bodyweightAndRunning(id: Gym.ID(uuid()), now: now))
      await gymAdded(saved)
    } catch {
      logger.error("Saving the no-gym choice failed: \(error)", category: .persistence)
      alert = .withoutGymFailed
    }
  }

  public func alertButtonTapped(_ action: TodayAlertAction?) async {
    alert = nil
    switch action {
    case .retryWithoutGym: await withoutGymButtonTapped()
    case .cancelStart: await cancelStart()
    case nil: break
    }
  }

  // MARK: Workout

  public func startWorkoutButtonTapped() {
    showCheckIn(for: .workout)
  }

  /// Warns first: rest is the better choice.
  public func trainAgainButtonTapped() {
    guard canTrainAgain else { return }
    showCheckIn(for: isEasingBackIn ? .walk : .easyWorkout)
  }

  /// One of the day's two sessions: what was in it and what the user wrote.
  public func doneSessionTapped(_ workout: Workout) {
    onWorkout(withLatestReview(workout))
  }

  private func showCheckIn(for session: CheckInModel.Session) {
    guard let gym, destination == nil else { return }
    let model = withDependencies(from: self) { CheckInModel(gymID: gym.id, session: session) }
    model.onStarted = { [weak self] workout in
      guard let self else { return }
      let earlier = session == .workout ? nil : latestWorkout.map(withLatestReview)
      destination = nil
      date = workout.startedAt
      show(workout, earlier: earlier)
    }
    model.onClose = { [weak self] in self?.destination = nil }
    // Something changed since the screen loaded (another start, midnight): show what is true now.
    model.onOutdated = { [weak self] in
      self?.destination = nil
      await self?.refresh()
    }
    destination = .checkIn(model)
  }

  public func finishWorkoutButtonTapped() {
    guard case let .active(workout) = content, destination == nil else { return }
    let model = withDependencies(from: self) { FinishWorkoutModel(workout: workout) }
    model.onFinished = { [weak self] workout in
      guard let self else { return }
      destination = nil
      date = workout.endedAt
      show(workout, earlier: earlierSession)
    }
    model.onClose = { [weak self] in self?.destination = nil }
    model.onOutdated = { [weak self] in
      self?.destination = nil
      await self?.refresh()
    }
    destination = .finish(model)
  }

  /// How to do the exercises of one card, during the workout and after it.
  public func workoutPartTapped(_ part: WorkoutPart) {
    guard destination == nil else { return }
    let model = withDependencies(from: self) { WorkoutPartModel(part: part, equipment: gym?.equipment ?? []) }
    model.onClose = { [weak self] in self?.destination = nil }
    destination = .part(model)
  }

  /// "Block done" on the current part, and the circle of any other one: a second tap removes the mark.
  public func partDoneToggled(_ part: Int) async {
    await mark(part, latestWorkout?.progress[part] == .done ? nil : .done)
  }

  public func skipPartButtonTapped(_ part: Int) async {
    await mark(part, .skipped)
  }

  /// A skipped part becomes the current one again.
  public func skippedPartTapped(_ part: Int) async {
    await mark(part, nil)
  }

  public func retrySavingProgressButtonTapped() async {
    await saveProgress()
  }

  private func mark(_ part: Int, _ mark: WorkoutProgress.Mark?) async {
    guard isWorkoutActive, let plan = latestWorkout?.plan, plan.parts.indices.contains(part) else { return }
    latestWorkout?.progress[part] = mark
    await saveProgress()
  }

  /// One save at a time, so quick taps are stored in order; the last one always wins.
  private func saveProgress() async {
    guard !isSavingProgress else { return }
    isSavingProgress = true
    defer { isSavingProgress = false }
    while let workout = latestWorkout, workout.progress != savedProgress {
      do {
        try await planClient.saveProgress(workout.id, workout.progress)
        savedProgress = workout.progress
        progressSaveFailed = false
      } catch PlanClientError.closed {
        // The start was cancelled: there is nothing left to mark.
        savedProgress = workout.progress
        await refresh()
        return
      } catch {
        logger.error("Saving workout progress failed: \(error)", category: .persistence)
        progressSaveFailed = true
        return
      }
    }
  }

  public func cancelStartButtonTapped() {
    alert = .confirmCancelStart
  }

  /// Development builds only: the daily limit would block trying out several workouts.
  public func resetTodayButtonTapped() async {
    do {
      try await planClient.resetToday()
    } catch {
      logger.error("Resetting today failed: \(error)", category: .persistence)
    }
    await refresh()
  }

  private func cancelStart() async {
    guard let latestWorkout else { return }
    do {
      try await planClient.cancelWorkout(latestWorkout.id)
    } catch PlanClientError.closed {
      alert = .cancelStartTooLate
    } catch {
      logger.error("Cancelling the start failed: \(error)", category: .persistence)
      alert = .cancelStartFailed
    }
    await refresh()
  }

  /// - Parameter progressBefore: the marks when loading began. Marks made since, or not saved yet,
  ///   are newer than what was loaded.
  private func show(_ workout: Workout?, earlier: Workout?, progressBefore: WorkoutProgress? = nil) {
    var workout = workout
    if let shown = latestWorkout, let progressBefore, shown.id == workout?.id, workout?.endedAt == nil,
      shown.progress != savedProgress || shown.progress != progressBefore {
      workout?.progress = shown.progress
    } else {
      savedProgress = workout?.progress ?? WorkoutProgress()
      progressSaveFailed = false
    }
    latestWorkout = workout
    earlierSession = earlier
    // A walk is not rated; the workout before it still can be.
    guard case let .done(latest) = content, let workout = [latest, earlier].compactMap(\.self).first(where: { $0.plan != nil })
    else {
      review = nil
      return
    }
    // Coming back to the screen must not reset what is being typed.
    if review?.workoutID != workout.id {
      review = withDependencies(from: self) { WorkoutReviewModel(workout: workout) }
    }
  }

  /// The review is saved while it is typed, so what is on screen is newer than what was loaded.
  private func withLatestReview(_ workout: Workout) -> Workout {
    guard let review, review.workoutID == workout.id else { return workout }
    var workout = workout
    workout.review = WorkoutReview(liked: review.liked, note: review.note)
    return workout
  }

  public func baselineTestsButtonTapped() {
    onBaselineTests(trainingProfile)
  }

  public func trainingProfileSaved(_ profile: TrainingProfile) {
    trainingProfile = profile
  }

  /// The first gym: it is where the user trains today and the one the plan is built for.
  public func gymAdded(_ gym: Gym) async {
    await gymChosen(gym)
    guard plannedGymID != gym.id else { return }
    do {
      guard var user = try await userClient.fetchUser() else { return }
      user.homeGymID = gym.id
      plannedGymID = try await userClient.updateUser(user).homeGymID
    } catch {
      // The gym itself is saved, and Today falls back to it.
      logger.error("Setting home gym failed: \(error)", category: .persistence)
    }
  }

  /// Another gym can mean another kind of workout, not only other exercises.
  public func gymChosen(_ gym: Gym) async {
    self.gym = gym
    do {
      let session = try await planClient.nextSession(trainingProfile, gym)
      if self.gym == gym { nextSession = session }
    } catch {
      logger.error("Loading the next session failed: \(error)", category: .persistence)
      if nextSession == nil {
        isLoaded = false
        loadFailed = true
      }
    }
  }
}
