/// Mobility or stretching for the warm-up and cool-down. Needs no equipment.
public struct Drill: Identifiable, Hashable, Decodable, Sendable {
  public enum Phase: String, Decodable, Sendable {
    case warmUp, coolDown
  }

  public let id: String
  /// Unique: a saved workout refers to a drill by its name.
  public let name: String
  /// How to do it, in one or two short sentences.
  public let summary: String
  public let guide: MovementGuide
  public let phase: Phase
  /// Movements it prepares for or follows. Empty suits any session.
  public let patterns: Set<MovementPattern>
  public let seconds: Int
  public let stress: Set<StressTag>
}
