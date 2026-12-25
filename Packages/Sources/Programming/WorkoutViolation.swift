import Models

/// Why a workout must not be shown.
public enum WorkoutViolation: Hashable, Sendable {
  case noMainPart
  case unknownTemplate(BlockTemplate.ID)
  case unknownExercise(String)
  /// Missing equipment, too advanced, or excluded by a limitation, today's pain or return mode.
  case forbiddenExercise(Exercise.ID)
  case forbiddenDrill(String)
  case forbiddenFormat(BlockFormat)
  case invalidDose(Exercise.ID)
  case tooManyRounds(BlockTemplate.ID)
  case rpeTooHigh(BlockTemplate.ID)
  case tooLong(minutes: Int)
  case tooMuchRunning
}
