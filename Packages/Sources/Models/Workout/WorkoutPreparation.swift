/// Warm-up or cool-down.
public struct WorkoutPreparation: Hashable, Codable, Sendable {
  public var minutes: Int
  public var items: [WorkoutItem]
  /// First loaded lift that deserves lighter sets before the work sets.
  public var rampUp: String?

  public init(minutes: Int, items: [WorkoutItem], rampUp: String? = nil) {
    self.minutes = minutes
    self.items = items
    self.rampUp = rampUp
  }
}
