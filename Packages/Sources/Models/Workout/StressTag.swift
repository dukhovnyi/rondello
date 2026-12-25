/// What an exercise loads. Limitations exclude exercises by these tags.
public enum StressTag: String, CaseIterable, Codable, Sendable {
  case overhead, hang, press, back, knee, hip, impact, wrist
  /// Pressing or holding a load overhead. Always comes together with `overhead`.
  case overheadPress = "overhead_press"
  case shoulderPull = "shoulder_pull"
}
