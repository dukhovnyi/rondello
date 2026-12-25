import Models
import SwiftUI

extension EquipmentGroup {
  public var title: LocalizedStringKey {
    switch self {
    case .engine: "Engine"
    case .raceStations: "Race stations"
    case .barbell: "Barbell"
    case .freeWeights: "Free weights"
    case .gymnastics: "Gymnastics"
    }
  }

  /// Shorter name for the filter chip.
  public var filterTitle: LocalizedStringKey {
    switch self {
    case .raceStations: "Race"
    default: title
    }
  }
}
