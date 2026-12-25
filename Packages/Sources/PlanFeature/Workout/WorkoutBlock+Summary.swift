import Foundation
import Models

extension WorkoutBlock {
  /// How to do the block, in one line: "5 sets · rest 2 min".
  var instructions: String {
    let count = rounds ?? 1
    let work: String
    switch format {
    case .sets, .superset: work = String(localized: "\(count) sets")
    case .rounds, .intervals: work = String(localized: "\(count) rounds")
    case .amrap: work = String(localized: "As many rounds as you can in \(minutes) min")
    case .emom: work = String(localized: "\(count) rounds · a new exercise every minute, rest until the next one")
    case .steady: work = String(localized: "One steady effort")
    case .forTime:
      if let scheme {
        work = String(localized: "\(scheme.map(String.init).joined(separator: "-")) reps of each, for time")
      } else if count > 1 {
        work = String(localized: "\(count) rounds for time")
      } else {
        work = String(localized: "Once through, for time")
      }
    }
    guard let restSeconds, restSeconds > 0 else { return work }
    return String(localized: "\(work) · rest \(WorkoutItem.time(restSeconds))")
  }

  /// The only guide for picking a weight until loads are tracked.
  var effort: String {
    category == .strength
      ? String(localized: "Effort up to \(rpeCap) of 10: stop with about \(10 - rpeCap) reps left")
      : String(localized: "Effort up to \(rpeCap) of 10")
  }
}

extension TrainingCategory {
  var title: String {
    switch self {
    case .strength: String(localized: "Strength")
    case .metcon: String(localized: "Metcon")
    case .engine: String(localized: "Engine")
    }
  }
}
