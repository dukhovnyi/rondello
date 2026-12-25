/// How the user feels right before training. It can only make the workout easier.
public struct CheckIn: Hashable, Codable, Sendable {
  public var feeling: Feeling
  public var symptoms: Set<Symptom>
  /// Hurts today, on top of the profile's lasting limitations.
  public var pain: Set<BodyArea>
  public var warningSigns: Set<WarningSign>

  public init(
    feeling: Feeling,
    symptoms: Set<Symptom> = [],
    pain: Set<BodyArea> = [],
    warningSigns: Set<WarningSign> = []
  ) {
    self.feeling = feeling
    self.symptoms = symptoms
    self.pain = pain
    self.warningSigns = warningSigns
  }

  public static let good = CheckIn(feeling: .good)

  /// Not `nil` when today is not a day to train. Warning signs win over a headache.
  public var restReason: RestReason? {
    if !warningSigns.isEmpty { return .warningSign }
    if symptoms.contains(.headache) { return .headache }
    return nil
  }
}
