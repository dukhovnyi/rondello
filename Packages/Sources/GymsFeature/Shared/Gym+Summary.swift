import Models
import SwiftUI

extension Gym {
  /// "Race-ready · 27 items"; only the count when the gym did not start from a real template.
  var summary: LocalizedStringKey {
    let count = equipment.count
    guard let kind = template.shortTitle else { return "^[\(count) item](inflect: true)" }
    return "\(Text(kind)) · ^[\(count) item](inflect: true)"
  }

  /// Ticked equipment in checklist order.
  var orderedEquipment: [Equipment] {
    Equipment.allCases.filter(equipment.contains)
  }
}

extension GymTemplate {
  /// Kind of gym next to its item count.
  var shortTitle: LocalizedStringKey? {
    switch self {
    case .raceReady: "Race-ready"
    case .functionalBox, .commercialGym, .hotel, .home, .outdoors, .hotelOrHome: title
    case .empty: nil
    }
  }
}
