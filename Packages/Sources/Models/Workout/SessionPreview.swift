/// What the next workout will be about, before its exercises are picked.
public struct SessionPreview: Hashable, Sendable {
  public struct Block: Hashable, Sendable {
    public var name: String
    public var category: TrainingCategory
    public var minutes: Int

    public init(name: String, category: TrainingCategory, minutes: Int) {
      self.name = name
      self.category = category
      self.minutes = minutes
    }
  }

  public var title: String
  public var mode: WorkoutPlan.Mode
  public var warmUpMinutes: Int
  public var blocks: [Block]
  public var coolDownMinutes: Int

  public init(title: String, mode: WorkoutPlan.Mode, warmUpMinutes: Int, blocks: [Block], coolDownMinutes: Int) {
    self.title = title
    self.mode = mode
    self.warmUpMinutes = warmUpMinutes
    self.blocks = blocks
    self.coolDownMinutes = coolDownMinutes
  }

  public var minutes: Int {
    warmUpMinutes + blocks.reduce(0) { $0 + $1.minutes } + coolDownMinutes
  }
}
