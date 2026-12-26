/// Why no workout is built today.
public enum RestReason: String, CaseIterable, Codable, Sendable {
  /// Chest pain, dizziness or fever: no training and no walk either.
  case warningSign
  /// Rest, or an easy walk.
  case headache
  /// Return mode allows only a few sessions a week at first.
  case weeklyLimit
  /// Return mode builds one workout a day.
  case easingBackIn

  public var allowsWalk: Bool { self != .warningSign }
}
