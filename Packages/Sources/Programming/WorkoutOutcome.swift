import Models

public enum WorkoutOutcome: Hashable, Sendable {
  case workout(WorkoutPlan)
  case rest(RestReason)
}
