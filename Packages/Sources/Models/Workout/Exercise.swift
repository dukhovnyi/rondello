import Tagged

/// One movement of the exercise library.
public struct Exercise: Identifiable, Hashable, Decodable, Sendable {
  /// Stable slug ("back_squat"). Never reused or renamed: saved workouts refer to it.
  public typealias ID = Tagged<Exercise, String>

  public let id: ID
  public let name: String
  /// How to do it, in one or two short sentences.
  public let summary: String
  public let guide: MovementGuide
  public let roles: Set<ExerciseRole>
  public let patterns: Set<MovementPattern>
  /// Any inner list is enough. Empty means no equipment.
  public let requiresAnyOf: [[Equipment]]
  /// 1 beginner … 3 advanced.
  public let level: Int
  public let loadable: Bool
  public let unit: DoseUnit
  /// Converts work time to a dose and back.
  public let secondsPerUnit: Double
  public let doseStep: Int
  /// Most units in one round.
  public let maxDose: Int
  public let stress: Set<StressTag>
  /// Used only when nothing better fits.
  public let fallbackOnly: Bool
  /// Dose in strength blocks; `nil` means the template's own reps.
  public let strengthReps: Int?

  /// Machines that count calories too: converts work time to calories and back.
  public let secondsPerCalorie: Double?

  /// Seconds of work in one unit, or `nil` when the exercise is not measured in it.
  public func seconds(per unit: DoseUnit) -> Double? {
    if unit == self.unit { return secondsPerUnit }
    return unit == .calories ? secondsPerCalorie : nil
  }

  public func isAvailable(with equipment: Set<Equipment>) -> Bool {
    requiresAnyOf.isEmpty || requiresAnyOf.contains { equipment.isSuperset(of: $0) }
  }
}
