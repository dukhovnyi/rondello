import Observation
import SwiftUINavigation

/// Owns the main flow after onboarding: which tab is selected, and each tab's own coordinator
/// (the other tabs get theirs once their features exist).
@Observable
public final class MainTabCoordinator: HashableObject {
  public private(set) var selectedTab: MainTab
  public let today: TodayCoordinator

  public init(selectedTab: MainTab = .today) {
    self.selectedTab = selectedTab
    self.today = TodayCoordinator()
  }

  /// Pushed screens (Profile) take the whole screen, as in Figma.
  public var isTabBarVisible: Bool {
    selectedTab != .today || today.path.isEmpty
  }

  public func tabTapped(_ tab: MainTab) {
    selectedTab = tab
  }
}
