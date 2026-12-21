/// What the weekly mix is optimised for. Raw values are persisted.
public enum TrainingGoal: String, CaseIterable, Codable, Sendable {
  case functionalFitness
  case fitnessRacing
  case hybrid
}
