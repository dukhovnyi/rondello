import CasePaths
import Dependencies
import Models
import Observation
import PlanFeature
import SwiftUINavigation

/// Owns navigation inside the Plan tab.
@Observable
public final class PlanCoordinator: HashableObject, @MainActor ProfileShowing {
  @CasePathable @dynamicMemberLookup
  public enum Path: Hashable {
    case profile(ProfilePath)
    case workout(Workout, isActive: Bool)
  }

  public let root: PlanModel
  public var path: [Path] = []

  /// Captured so child models see the same dependencies (`withDependencies(from:)`).
  @ObservationIgnored @Dependency(\.self) private var dependencies

  func step(_ profile: ProfilePath) -> Path { .profile(profile) }

  public init() {
    root = PlanModel()
    root.onProfile = { [weak self] in self?.showProfile() }
    root.onWorkout = { [weak self] in self?.showWorkout($0, isActive: $1) }
    root.onChooseDays = { [weak self] in self?.showSchedule(of: $0) }
  }

  private func showWorkout(_ workout: Workout, isActive: Bool) {
    // A double tap must not push the workout twice.
    guard path.isEmpty else { return }
    path.append(.workout(workout, isActive: isActive))
  }
}
