/// Three simple tests used instead of a 1RM. Each value is optional:
/// `nil` means "test in my first session".
public struct BaselineTests: Hashable, Codable, Sendable {
  /// Weight for 10 smooth goblet squats at RPE ~6.
  public var gobletSquatKg: Double?
  /// Steady 500 m row, in seconds.
  public var row500mSeconds: Int?
  /// Max push-ups with good form.
  public var pushUps: Int?

  public init(gobletSquatKg: Double? = nil, row500mSeconds: Int? = nil, pushUps: Int? = nil) {
    self.gobletSquatKg = gobletSquatKg
    self.row500mSeconds = row500mSeconds
    self.pushUps = pushUps
  }

  public static let notTested = BaselineTests()
}
