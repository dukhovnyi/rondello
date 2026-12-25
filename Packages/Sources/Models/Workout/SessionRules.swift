import Tagged

/// Numbers of the builder that are not tied to one template. Draft: not reviewed by a coach.
public struct SessionRules: Hashable, Decodable, Sendable {
  public struct Timing: Hashable, Decodable, Sendable {
    public let sessionMinutes: Int
    public let warmUp: Int
    public let coolDown: Int
  }

  public struct Okay: Hashable, Decodable, Sendable {
    public let volume: Double
    public let rpeReduction: Int
  }

  public struct NotGreat: Hashable, Decodable, Sendable {
    public let warmUp: Int
    public let coolDown: Int
    public let templates: [BlockTemplate.ID]
  }

  public let timing: [Timing]
  /// Sessions this short hold one block of the scheme.
  public let singleBlockUpToMinutes: Int
  /// Added when time is left, in this order.
  public let fillers: [BlockTemplate.ID]
  public let defaultRpeCap: Int
  public let okay: Okay
  public let notGreat: NotGreat
  public let recoveryWalkMinutes: Int
}
