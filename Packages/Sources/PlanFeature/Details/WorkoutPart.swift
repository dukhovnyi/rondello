import Foundation
import Models

/// One card of a workout.
public enum WorkoutPart: Hashable, Sendable {
  case warmUp(WorkoutPreparation)
  case block(WorkoutBlock)
  case coolDown(WorkoutPreparation)

  var name: String {
    switch self {
    case .warmUp: String(localized: "Warm-up")
    case let .block(block): block.name
    case .coolDown: String(localized: "Cool-down")
    }
  }

  var minutes: Int {
    switch self {
    case let .warmUp(part), let .coolDown(part): part.minutes
    case let .block(block): block.minutes
    }
  }

  var items: [WorkoutItem] {
    switch self {
    case let .warmUp(part), let .coolDown(part): part.items
    case let .block(block): block.items
    }
  }

  var category: TrainingCategory? {
    guard case let .block(block) = self else { return nil }
    return block.category
  }

  /// How to do the part as a whole.
  var instructions: String? {
    guard case let .block(block) = self else { return nil }
    return block.instructions
  }

  /// What to keep in mind while doing it.
  var notes: [String] {
    switch self {
    case let .block(block):
      return [block.effort]
    case let .warmUp(part), let .coolDown(part):
      var notes: [String] = []
      if part.items.contains(where: { $0.exerciseID != nil }) {
        notes.append(String(localized: "Start easy: you should be able to talk."))
      }
      if let rampUp = part.rampUp {
        notes.append(String(localized: "Then 2 or 3 lighter sets of \(rampUp) before the first work set."))
      }
      return notes
    }
  }
}

extension WorkoutPlan {
  /// Every card in order. The index of a card is its part in `WorkoutProgress`.
  public var parts: [WorkoutPart] {
    [.warmUp(warmUp)] + blocks.map(WorkoutPart.block) + [.coolDown(coolDown)]
  }
}
