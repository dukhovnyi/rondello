/// What came out of tapping Start workout.
public enum WorkoutStart: Hashable, Sendable {
  case started(Workout)
  case restAdvised(RestReason)
}
