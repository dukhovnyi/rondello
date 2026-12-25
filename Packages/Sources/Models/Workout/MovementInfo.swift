/// How to do one line of a workout: an exercise or a drill.
public struct MovementInfo: Identifiable, Hashable, Sendable {
  /// ID of the exercise or drill. The glyph is named after it.
  public let id: String
  /// One or two short sentences.
  public let summary: String

  public init(id: String, summary: String) {
    self.id = id
    self.summary = summary
  }
}
