import Tagged

/// Shape of a block: format, time and slots. The builder fills the slots with exercises.
public struct BlockTemplate: Identifiable, Hashable, Decodable, Sendable {
  public typealias ID = Tagged<BlockTemplate, String>

  public let id: ID
  public let name: String
  /// Short word for the session title ("Legs", "Engine").
  public let focus: String
  public let category: TrainingCategory
  public let format: BlockFormat
  public let minutes: Int
  public let sets: Int?
  public let rounds: Int?
  /// Reps per round of a descending or rising scheme (21-15-9).
  public let scheme: [Int]?
  public let restSec: Int?
  public let rpeCap: Int?
  public let slots: [BlockSlot]
  /// Takes turns with these templates in gyms where every slot can be filled as written.
  public let replaces: [ID]?
  /// Steps in for these templates when they cannot be done as written (no barbell, a limitation).
  public let fallbackFor: [ID]?
}
