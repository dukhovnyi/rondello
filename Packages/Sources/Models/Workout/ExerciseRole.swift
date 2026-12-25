/// Kind of slot an exercise can fill. Raw values match `training-content.json`.
public enum ExerciseRole: String, CaseIterable, Codable, Sendable {
  case strength, metcon, engine, station, core
}
