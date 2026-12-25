import Models
import SwiftUI

extension GymTemplate {
  public var title: LocalizedStringKey {
    switch self {
    case .functionalBox: "Functional box"
    case .raceReady: "Race-ready gym"
    case .commercialGym: "Commercial gym"
    case .hotel: "Hotel"
    case .home: "Home"
    case .outdoors: "Outdoors"
    case .hotelOrHome: "Hotel or home"
    case .empty: "Start empty"
    }
  }

  /// Under the checklist title: why these items are already ticked.
  public var checklistHint: LocalizedStringKey {
    switch self {
    case .functionalBox: "Pre-ticked for a functional box. Untick what's missing."
    case .raceReady: "Pre-ticked for a race-ready gym. Untick what's missing."
    case .commercialGym: "Pre-ticked for a commercial gym. Untick what's missing."
    case .hotel: "Pre-ticked for a hotel gym. Untick what's missing."
    case .home: "Pre-ticked for a home gym. Untick what's missing."
    case .outdoors: "Pre-ticked for training outdoors. Untick what's missing."
    case .hotelOrHome: "Pre-ticked for a hotel or home gym. Untick what's missing."
    case .empty: "Tick what you have."
    }
  }
}
