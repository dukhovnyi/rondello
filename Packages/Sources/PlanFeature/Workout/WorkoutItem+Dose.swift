import Foundation
import Models

extension WorkoutItem {
  /// "10 reps", "400 m", "45 s", "4 min", "12 cal". Empty when the block's scheme gives the reps.
  var dose: String {
    guard let amount else { return "" }
    switch unit {
    case .reps: return String(localized: "\(amount) reps")
    case .meters: return String(localized: "\(amount) m")
    case .calories: return String(localized: "\(amount) cal")
    case .seconds: return Self.time(amount)
    }
  }

  /// "45 s", "90 s", "4 min", "2:30 min".
  static func time(_ seconds: Int) -> String {
    let (minutes, rest) = seconds.quotientAndRemainder(dividingBy: 60)
    if seconds < 120 { return String(localized: "\(seconds) s") }
    if rest == 0 { return String(localized: "\(minutes) min") }
    return String(localized: "\(minutes):\(rest < 10 ? "0" : "")\(rest) min")
  }
}
