import Foundation

/// Parses what the user types into the three baseline fields.
/// Empty text means "not tested" (`.some(nil)`); text that cannot be a real result is invalid (`nil`).
nonisolated enum BaselineInput {
  static let gobletSquatKgRange = 1.0...150.0
  static let row500mSecondsRange = 60...600
  static let pushUpsRange = 0...200

  static func gobletSquatKg(_ text: String) -> Double?? {
    let trimmed = text.trimmingCharacters(in: .whitespaces)
    guard !trimmed.isEmpty else { return .some(nil) }
    guard let value = Double(trimmed.replacingOccurrences(of: ",", with: ".")),
          gobletSquatKgRange.contains(value)
    else { return nil }
    return .some(value)
  }

  /// Accepts "2:05" or plain seconds ("125").
  static func row500mSeconds(_ text: String) -> Int?? {
    let trimmed = text.trimmingCharacters(in: .whitespaces)
    guard !trimmed.isEmpty else { return .some(nil) }
    let parts = trimmed.split(separator: ":", omittingEmptySubsequences: false)
    let seconds: Int?
    switch parts.count {
    case 1:
      seconds = Int(parts[0])
    case 2:
      guard let minutes = Int(parts[0]), let secs = Int(parts[1]), parts[1].count == 2, secs < 60 else {
        return nil
      }
      seconds = minutes * 60 + secs
    default:
      seconds = nil
    }
    guard let seconds, row500mSecondsRange.contains(seconds) else { return nil }
    return .some(seconds)
  }

  static func pushUps(_ text: String) -> Int?? {
    let trimmed = text.trimmingCharacters(in: .whitespaces)
    guard !trimmed.isEmpty else { return .some(nil) }
    guard let value = Int(trimmed), pushUpsRange.contains(value) else { return nil }
    return .some(value)
  }

  static func format(rowSeconds seconds: Int) -> String {
    String(format: "%d:%02d", seconds / 60, seconds % 60)
  }

  static func format(kg: Double) -> String {
    kg.rounded() == kg ? String(Int(kg)) : String(kg)
  }
}
