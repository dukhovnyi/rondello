import SwiftUI

/// Root sections of the app, in tab bar order.
public enum MainTab: CaseIterable, Hashable, Sendable {
  case today, plan, progress, gyms

  var title: LocalizedStringKey {
    switch self {
    case .today: "Today"
    case .plan: "Plan"
    case .progress: "Progress"
    case .gyms: "Gyms"
    }
  }

  var systemImage: String {
    switch self {
    case .today: "bolt"
    case .plan: "calendar"
    case .progress: "chart.line.uptrend.xyaxis"
    case .gyms: "mappin.circle"
    }
  }
}
