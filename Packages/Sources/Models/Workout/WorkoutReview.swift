/// What the user thought of a workout.
public struct WorkoutReview: Hashable, Codable, Sendable {
  /// `nil` until the user answers.
  public var liked: Bool?
  public var note: String

  public init(liked: Bool? = nil, note: String = "") {
    self.liked = liked
    self.note = note
  }
}
