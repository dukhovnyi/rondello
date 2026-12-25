import Tagged

/// The versioned content the builder works from: exercises, templates, schemes and rules.
public struct TrainingContent: Hashable, Decodable, Sendable {
  public static let supportedSchemaVersion = 2

  public let schemaVersion: Int
  public let contentVersion: String
  public let limitations: [String: Set<StressTag>]
  /// Used for the shoulder instead of `limitations` when only overhead work is a problem.
  public let overheadOnlyShoulder: Set<StressTag>
  public let patternFamilies: [Set<MovementPattern>]
  public let exercises: [Exercise]
  public let substitutions: [ExerciseSubstitution]
  public let templates: [BlockTemplate]
  public let weeks: [WeekScheme]
  public let drills: [Drill]
  public let sessionRules: SessionRules
  public let returnMode: ReturnModeRules

  public func template(_ id: BlockTemplate.ID) -> BlockTemplate? {
    templates.first { $0.id == id }
  }

  public func exercise(_ id: Exercise.ID) -> Exercise? {
    exercises.first { $0.id == id }
  }

  /// `nil` when the movement is not in the library any more.
  public func info(for item: WorkoutItem) -> MovementInfo? {
    if let id = item.exerciseID {
      return exercise(id).map { MovementInfo(id: $0.id.rawValue, summary: $0.summary) }
    }
    return drills.first { $0.name == item.name }.map { MovementInfo(id: $0.id, summary: $0.summary) }
  }

  /// Everything that must not be loaded when these areas hurt or are limited.
  public func excludedStress(for areas: Set<BodyArea>) -> Set<StressTag> {
    areas.reduce(into: []) { $0.formUnion(limitations[$1.rawValue] ?? []) }
  }

  public func excludedStress(for limitations: Limitations) -> Set<StressTag> {
    guard limitations.areas.contains(.shoulder), limitations.shoulderOverheadOnly else {
      return excludedStress(for: limitations.areas)
    }
    return excludedStress(for: limitations.areas.subtracting([.shoulder])).union(overheadOnlyShoulder)
  }
}
