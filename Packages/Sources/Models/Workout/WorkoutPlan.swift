/// A complete built workout: warm-up, main part and cool-down.
public struct WorkoutPlan: Hashable, Codable, Sendable {
  public enum Mode: String, Codable, Sendable {
    case standard
    /// Short and easy, because the user does not feel great or has already trained today.
    case light
    /// Coming back after a break.
    case returning
  }

  public var title: String
  public var mode: Mode
  /// `nil` when the workout does not move the queue (light days).
  public var position: SessionPosition?
  public var warmUp: WorkoutPreparation
  public var blocks: [WorkoutBlock]
  public var coolDown: WorkoutPreparation
  public var contentVersion: String

  public init(
    title: String,
    mode: Mode,
    position: SessionPosition?,
    warmUp: WorkoutPreparation,
    blocks: [WorkoutBlock],
    coolDown: WorkoutPreparation,
    contentVersion: String
  ) {
    self.title = title
    self.mode = mode
    self.position = position
    self.warmUp = warmUp
    self.blocks = blocks
    self.coolDown = coolDown
    self.contentVersion = contentVersion
  }

  public var minutes: Int {
    warmUp.minutes + blocks.reduce(0) { $0 + $1.minutes } + coolDown.minutes
  }
}
