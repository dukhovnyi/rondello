/// Areas the plan should avoid loading. Raw values are persisted.
public enum BodyArea: String, CaseIterable, Codable, Sendable {
  case shoulder, elbow, wrist, lowerBack, hip, knee, ankle
}
