/// Detailed explanation of one exercise or drill.
public struct MovementGuide: Hashable, Decodable, Sendable {
  /// In order, one short instruction each.
  public let steps: [String]
  /// What makes a rep, a second or a metre count. `nil` when there is nothing to judge.
  public let standard: String?
  public let mistakes: [String]
  public let easier: String?

  public init(steps: [String], standard: String? = nil, mistakes: [String] = [], easier: String? = nil) {
    self.steps = steps
    self.standard = standard
    self.mistakes = mistakes
    self.easier = easier
  }
}
