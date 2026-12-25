import Foundation
import Models

/// A template with its volume decided and its slots still empty.
struct BlockDraft {
  let template: BlockTemplate
  private(set) var minutes: Int
  private(set) var rounds: Int?
  private(set) var scheme: [Int]?
  private(set) var restSeconds: Int?
  /// Shrinks the work of single-round blocks.
  private(set) var workScale = 1.0

  static let minimumAmrapMinutes = 6

  init(_ template: BlockTemplate, volume: Double, restPerWork: Double? = nil) {
    self.template = template
    minutes = template.minutes
    restSeconds = template.restSec
    let base = template.sets ?? template.rounds
    let work = template.slots.reduce(0) { $0 + ($1.workSeconds ?? 0) }
    if template.format == .intervals, let restPerWork { restSeconds = Int(work * restPerWork) }

    switch template.format {
    case .amrap:
      minutes = max(min(Self.minimumAmrapMinutes, template.minutes), Int((Double(template.minutes) * volume).rounded()))
    case .forTime where template.scheme != nil:
      scheme = template.scheme?.map { min($0, max(2, Int((Double($0) * volume).rounded()))) }
      minutes = Self.share(template.minutes, volume)
    default:
      if let base, base > 1 {
        let count = min(base, max(2, Int((Double(base) * volume).rounded())))
        rounds = count
        if template.format == .intervals, restPerWork != nil, let restSeconds {
          minutes = Int((Double(count) * (work + Double(restSeconds)) / 60).rounded(.up))
        } else {
          minutes = Self.share(template.minutes, Double(count) / Double(base))
        }
      } else {
        workScale = volume
        minutes = Self.share(template.minutes, volume)
      }
    }
  }

  private static func share(_ minutes: Int, _ factor: Double) -> Int {
    // The tolerance keeps floating-point noise from adding a minute.
    Int((Double(minutes) * factor - 1e-9).rounded(.up))
  }
}
