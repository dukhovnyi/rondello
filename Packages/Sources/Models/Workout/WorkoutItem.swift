import Tagged

/// One line of a workout: an exercise or a drill with its dose.
public struct WorkoutItem: Hashable, Codable, Sendable {
  /// `nil` for mobility and stretching.
  public var exerciseID: Exercise.ID?
  /// Copied from the library, so a content update never changes a saved workout.
  public var name: String
  /// `nil` when the block's scheme gives the reps.
  public var amount: Int?
  public var unit: DoseUnit

  public init(exerciseID: Exercise.ID? = nil, name: String, amount: Int?, unit: DoseUnit) {
    self.exerciseID = exerciseID
    self.name = name
    self.amount = amount
    self.unit = unit
  }
}
