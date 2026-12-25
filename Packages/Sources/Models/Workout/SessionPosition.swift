/// Where a workout stood in its queue of sessions.
public struct SessionPosition: Hashable, Codable, Sendable {
  /// Identifies the queue: goal, days and length. Another queue starts from its first session.
  public var queue: String
  public var index: Int

  public init(queue: String, index: Int) {
    self.queue = queue
    self.index = index
  }
}
