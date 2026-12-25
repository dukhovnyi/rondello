/// How a block is performed. Raw values match `training-content.json` and are persisted.
public enum BlockFormat: String, CaseIterable, Codable, Sendable {
  case sets, superset, rounds, amrap, emom, intervals, steady
  case forTime = "for_time"
}
