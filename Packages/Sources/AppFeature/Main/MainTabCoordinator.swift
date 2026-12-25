import Observation
import SwiftUINavigation

/// Owns the main flow after onboarding: which tab is selected, and each tab's own coordinator
/// (the other tabs get theirs once their features exist).
@Observable
public final class MainTabCoordinator: HashableObject {
  public private(set) var selectedTab: MainTab
  public let today: TodayCoordinator
  public let gyms: GymsCoordinator

  public init(selectedTab: MainTab = .today) {
    self.selectedTab = selectedTab
    self.today = TodayCoordinator()
    self.gyms = GymsCoordinator()
  }

  /// Pushed screens (Profile, Edit gym) take the whole screen, as in Figma.
  public var isTabBarVisible: Bool {
    switch selectedTab {
    case .today: today.path.isEmpty
    case .gyms: gyms.path.isEmpty
    case .plan, .progress: true
    }
  }

  public func tabTapped(_ tab: MainTab) {
    selectedTab = tab
  }
}
