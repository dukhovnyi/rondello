import Foundation
import Models

/// One-line values for the profile rows.
extension TrainingProfile {
  var goalSummary: String {
    switch goal {
    case .functionalFitness: String(localized: "Functional fitness")
    case .fitnessRacing: String(localized: "Fitness racing")
    case .hybrid: String(localized: "Hybrid")
    case nil: String(localized: "Not set")
    }
  }

  var scheduleSummary: String {
    String(localized: "\(schedule.daysPerWeek) × \(schedule.sessionMinutes) min")
  }

  var returnModeSummary: String {
    isReturnMode ? String(localized: "On") : String(localized: "Off")
  }

  /// "Lower back, knee": only the first area is capitalized.
  var limitationsSummary: String {
    let names = BodyArea.allCases.filter(limitations.areas.contains).map { area in
      area == .shoulder && limitations.shoulderOverheadOnly ? String(localized: "Shoulder (overhead)") : area.name
    }
    guard let first = names.first else { return String(localized: "None") }
    return ([first] + names.dropFirst().map { $0.lowercased() }).joined(separator: ", ")
  }
}

private extension BodyArea {
  var name: String {
    switch self {
    case .shoulder: String(localized: "Shoulder")
    case .elbow: String(localized: "Elbow")
    case .wrist: String(localized: "Wrist")
    case .lowerBack: String(localized: "Lower back")
    case .hip: String(localized: "Hip")
    case .knee: String(localized: "Knee")
    case .ankle: String(localized: "Ankle")
    }
  }
}
