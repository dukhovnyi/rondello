import Tagged

/// Ranked replacements for one exercise.
public struct ExerciseSubstitution: Hashable, Decodable, Sendable {
  public let exercise: Exercise.ID
  public let alternatives: [Exercise.ID]
}
