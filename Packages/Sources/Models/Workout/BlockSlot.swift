import Tagged

/// A place in a block: what kind of exercise goes there and how much of it.
public struct BlockSlot: Hashable, Decodable, Sendable {
  public let role: ExerciseRole
  public let patterns: Set<MovementPattern>
  /// Tried first, in order.
  public let prefer: [Exercise.ID]
  /// The slot is made for exactly these; the least used one wins. `nil` means anything that fits `patterns`.
  public let anyOf: [Exercise.ID]?
  public let reps: Int?
  public let workSeconds: Double?
}
