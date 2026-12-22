import Observation
import SwiftUINavigation

/// Owns the main flow after onboarding: which tab is selected.
/// Each tab's own coordinator will live here once its feature exists.
@Observable
public final class MainTabCoordinator: HashableObject {
  public private(set) var selectedTab: MainTab

  public init(selectedTab: MainTab = .today) {
    self.selectedTab = selectedTab
  }

  public func tabTapped(_ tab: MainTab) {
    selectedTab = tab
  }
}
