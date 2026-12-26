/// What the user marked in a workout. A part is a card of the plan, in order: warm-up, blocks, cool-down.
/// Kept apart from the plan, which never changes after the start.
public struct WorkoutProgress: Hashable, Codable, Sendable {
  public enum Mark: String, Codable, Sendable {
    case done
    /// Passed over. Not done, and the user can come back to it.
    case skipped
  }

  /// By the part's index. Parts without a mark are still to do.
  public private(set) var marks: [Int: Mark]

  public init(marks: [Int: Mark] = [:]) {
    self.marks = marks
  }

  /// `nil` removes the mark.
  public subscript(part: Int) -> Mark? {
    get { marks[part] }
    set { marks[part] = newValue }
  }

  /// The first part without a mark; `nil` when none is left.
  public func currentPart(of count: Int) -> Int? {
    (0..<count).first { marks[$0] == nil }
  }
}
