import CasePaths
import Dependencies
import GymClient
import GymsFeature
import IssueReporting
import LoggerClient
import Models
import Observation
import OnboardingFeature
import SwiftUINavigation
import UserClient

/// Drives onboarding: Welcome → value pages → seven steps → finished.
///
/// Every step writes its answer before moving on, and the step is marked done, so an interrupted
/// onboarding resumes at the first unfinished step with every earlier answer filled in.
/// "Set up later" on the gym step finishes onboarding right away; Today picks up the rest.
/// Lives in `AppFeature` because it composes screens from `OnboardingFeature` and `GymsFeature`.
@Observable
public final class OnboardingCoordinator: HashableObject {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case intro(IntroModel)
    case goal(GoalModel)
    case startingPoint(StartingPointModel)
    case schedule(ScheduleModel)
    case limitations(LimitationsModel)
    case addGym(AddGymModel)
    case equipment(EquipmentChecklistModel)
    case baselineTests(BaselineTestsModel)

    /// The step this screen belongs to; `nil` for the value pages.
    public var step: OnboardingStep? {
      switch self {
      case .intro: nil
      case .goal: .goal
      case .startingPoint: .startingPoint
      case .schedule: .schedule
      case .limitations: .limitations
      case .addGym: .gym
      case .equipment: .equipment
      case .baselineTests: .baselineTests
      }
    }
  }

  public enum FinishAlertAction: Equatable, Sendable {
    case retry
  }

  public let welcome: WelcomeModel
  public var path: [Path] = []
  public var alert: AlertState<FinishAlertAction>?
  public private(set) var profile: TrainingProfile
  public private(set) var gym: Gym?
  public var onFinished: () -> Void = unimplemented("OnboardingCoordinator.onFinished")

  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  private var user: UserProfile

  public init(user: UserProfile, progress: OnboardingProgress, profile: TrainingProfile, gym: Gym?) {
    self.user = user
    self.profile = profile
    self.gym = gym
    self.welcome = WelcomeModel()
    bind(welcome)
    resume(from: progress)
  }

  public func backButtonTapped() {
    guard !path.isEmpty else { return }
    path.removeLast()
  }

  public func alertButtonTapped(_ action: FinishAlertAction?) async {
    alert = nil
    if action == .retry { await finish() }
  }

  // MARK: - Resume

  /// Rebuilds the screens up to the first unfinished step, so Back still walks through earlier answers.
  private func resume(from progress: OnboardingProgress) {
    guard !progress.completedSteps.isEmpty else { return }
    // Every step done but not finished (finishing failed): land on the last step again.
    let next = progress.nextStep ?? .baselineTests
    for step in OnboardingStep.allCases {
      guard let screen = makeScreen(for: step) else { break }
      path.append(screen)
      if step == next { break }
    }
  }

  // MARK: - Screens

  private func makeScreen(for step: OnboardingStep) -> Path? {
    switch step {
    case .goal:
      let model = withDependencies(from: self) { GoalModel(profile: profile) }
      model.onContinue = { [weak self] in await self?.profileStepFinished(.goal, profile: $0) }
      return .goal(model)
    case .startingPoint:
      let model = withDependencies(from: self) { StartingPointModel(profile: profile) }
      model.onContinue = { [weak self] in await self?.profileStepFinished(.startingPoint, profile: $0) }
      return .startingPoint(model)
    case .schedule:
      let model = withDependencies(from: self) { ScheduleModel(profile: profile) }
      model.onContinue = { [weak self] in await self?.profileStepFinished(.schedule, profile: $0) }
      return .schedule(model)
    case .limitations:
      let model = withDependencies(from: self) { LimitationsModel(profile: profile) }
      model.onContinue = { [weak self] in await self?.profileStepFinished(.limitations, profile: $0) }
      return .limitations(model)
    case .gym:
      let model = withDependencies(from: self) { AddGymModel(gym: gym) }
      model.onContinue = { [weak self] in await self?.gymCreated($0) }
      // Baseline tests are skipped too: Today asks for the gym first, then offers the tests.
      model.onSetUpLater = { [weak self] in await self?.finish() }
      return .addGym(model)
    case .equipment:
      // The checklist needs a gym; without one the user is sent back to create it.
      guard let gym else { return nil }
      let model = withDependencies(from: self) { EquipmentChecklistModel(gym: gym) }
      model.onSaved = { [weak self] in await self?.equipmentSaved($0) }
      return .equipment(model)
    case .baselineTests:
      let model = withDependencies(from: self) { BaselineTestsModel(profile: profile) }
      model.onFinished = { [weak self] in await self?.baselineFinished($0) }
      return .baselineTests(model)
    }
  }

  private func bind(_ welcome: WelcomeModel) {
    welcome.onGetStarted = { [weak self] in
      guard let self else { return }
      let intro = withDependencies(from: self) { IntroModel() }
      intro.onContinue = { [weak self] in self?.push(.goal) }
      path.append(.intro(intro))
    }
  }

  private func push(_ step: OnboardingStep) {
    guard let screen = makeScreen(for: step) else { return }
    path.append(screen)
  }

  // MARK: - Step results

  private func profileStepFinished(_ step: OnboardingStep, profile: TrainingProfile) async {
    self.profile = profile
    await markCompleted(step)
    if let next = step.next { push(next) }
  }

  private func gymCreated(_ gym: Gym) async {
    self.gym = gym
    if user.homeGymID != gym.id {
      var updated = user
      updated.homeGymID = gym.id
      do {
        user = try await userClient.updateUser(updated)
      } catch {
        // The gym itself is saved; the home-gym link is retried when the gym step runs again.
        logger.error("Setting home gym failed: \(error)", category: .onboarding)
      }
    }
    await markCompleted(.gym)
    push(.equipment)
  }

  private func equipmentSaved(_ gym: Gym) async {
    self.gym = gym
    await markCompleted(.equipment)
    push(.baselineTests)
  }

  private func baselineFinished(_ profile: TrainingProfile) async {
    self.profile = profile
    await markCompleted(.baselineTests)
    await finish()
  }

  private func finish() async {
    do {
      _ = try await userClient.completeOnboarding()
      onFinished()
    } catch {
      logger.error("Completing onboarding failed: \(error)", category: .onboarding)
      alert = .completeOnboardingFailed
    }
  }

  /// Progress is a resume hint: the answer is already saved, so a failure here is logged, not shown.
  private func markCompleted(_ step: OnboardingStep) async {
    do {
      _ = try await userClient.completeOnboardingStep(step)
    } catch {
      logger.error("Marking \(step.rawValue) done failed: \(error)", category: .onboarding)
    }
  }
}

extension OnboardingStep {
  var next: OnboardingStep? {
    let all = Self.allCases
    guard let index = all.firstIndex(of: self), index + 1 < all.count else { return nil }
    return all[index + 1]
  }
}

extension AlertState where Action == OnboardingCoordinator.FinishAlertAction {
  public static var completeOnboardingFailed: Self {
    AlertState {
      TextState("Couldn't save your progress")
    } actions: {
      ButtonState(action: .retry) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Nothing you entered was lost. Please try again.")
    }
  }
}
