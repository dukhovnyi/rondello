import Models

/// What the exercise guide shows: one line of a workout and how to do it.
public struct ExerciseGuide: Hashable, Sendable {
  public let item: WorkoutItem
  public let info: MovementInfo
  /// What to use in the gym of the workout. Empty when nothing is needed.
  public let equipment: [Equipment]
  /// Name of the block it belongs to.
  public let partName: String

  /// `nil` for drills.
  var pattern: String? {
    if info.patterns.contains(.mono) { return MovementPattern.mono.title }
    let titles = MovementPattern.allCases.filter(info.patterns.contains).prefix(2).map(\.title)
    return titles.isEmpty ? nil : titles.joined(separator: " + ")
  }

  /// Seconds and metres are not reps.
  var countsReps: Bool { item.unit == .reps }
}
