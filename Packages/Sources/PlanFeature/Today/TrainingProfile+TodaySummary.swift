import Foundation
import Models

extension TrainingProfile {
  /// "Hybrid · 4 days a week".
  var goalAndDaysSummary: String {
    let days = String(localized: "\(schedule.daysPerWeek) days a week")
    guard let goalName else { return days }
    return "\(goalName) · \(days)"
  }

  private var goalName: String? {
    switch goal {
    case .functionalFitness: String(localized: "Functional fitness")
    case .fitnessRacing: String(localized: "Fitness racing")
    case .hybrid: String(localized: "Hybrid")
    case nil: nil
    }
  }
}
