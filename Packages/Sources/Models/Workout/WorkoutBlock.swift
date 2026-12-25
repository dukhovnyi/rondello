import Tagged

/// One block of the main part.
public struct WorkoutBlock: Hashable, Codable, Sendable {
  public var templateID: BlockTemplate.ID
  public var name: String
  public var category: TrainingCategory
  public var format: BlockFormat
  public var minutes: Int
  /// Sets or rounds; `nil` for AMRAP, schemes and steady work.
  public var rounds: Int?
  public var scheme: [Int]?
  public var restSeconds: Int?
  public var rpeCap: Int
  public var items: [WorkoutItem]

  public init(
    templateID: BlockTemplate.ID,
    name: String,
    category: TrainingCategory,
    format: BlockFormat,
    minutes: Int,
    rounds: Int? = nil,
    scheme: [Int]? = nil,
    restSeconds: Int? = nil,
    rpeCap: Int,
    items: [WorkoutItem]
  ) {
    self.templateID = templateID
    self.name = name
    self.category = category
    self.format = format
    self.minutes = minutes
    self.rounds = rounds
    self.scheme = scheme
    self.restSeconds = restSeconds
    self.rpeCap = rpeCap
    self.items = items
  }
}
