import Observation
import SwiftUINavigation

/// Owns the main flow after onboarding: which tab is selected, and each tab's own coordinator
/// (Progress gets its own once its feature exists).
@Observable
public final class MainTabCoordinator: HashableObject {
  public private(set) var selectedTab: MainTab
  public let today: TodayCoordinator
  public let plan: PlanCoordinator
  public let gyms: GymsCoordinator

  public init(selectedTab: MainTab = .today) {
    self.selectedTab = selectedTab
    self.today = TodayCoordinator()
    self.plan = PlanCoordinator()
    self.gyms = GymsCoordinator()
  }

  /// Pushed screens (Profile, Edit gym) take the whole screen, as in Figma.
  public var isTabBarVisible: Bool {
    switch selectedTab {
    case .today: today.path.isEmpty
    case .gyms: gyms.path.isEmpty
    case .plan: plan.path.isEmpty
    case .progress: true
    }
  }

  /// Reminds that a workout is going on while another tab is open.
  public func showsLiveDot(on tab: MainTab) -> Bool {
    tab == .today && selectedTab != .today && today.root.isWorkoutActive
  }

  public func tabTapped(_ tab: MainTab) {
    selectedTab = tab
  }
}
