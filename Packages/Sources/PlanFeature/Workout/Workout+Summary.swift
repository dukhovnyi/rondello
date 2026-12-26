import DesignSystem
import Foundation
import Models
import SwiftUI

extension Workout {
  var title: String { plan?.title ?? String(localized: "Recovery walk") }

  /// "47 min"; `nil` when the user never tapped Finish.
  var durationText: String? { duration.map { Duration.seconds($0).minutesText } }

  /// "18:05 – 18:52"; `nil` when the user never tapped Finish.
  var timeRangeText: String? {
    endedAt.map { "\(startedAt.formatted(date: .omitted, time: .shortened)) – \($0.formatted(date: .omitted, time: .shortened))" }
  }

  /// "18:05 – 18:52 · 47 min".
  var timeSummary: String? {
    guard let timeRangeText, let durationText else { return nil }
    return "\(timeRangeText) · \(durationText)"
  }

  /// Thumb up or down; nothing when the user did not answer.
  var reactionMark: DSHeroCard.Mark? {
    switch review?.liked {
    case true: .init(systemImage: "hand.thumbsup", accessibilityLabel: "You liked this workout")
    case false: .init(systemImage: "hand.thumbsdown", accessibilityLabel: "You didn't like this workout")
    case nil: nil
    }
  }
}
