/// Training category as the design system draws it. Features map their domain type to this
/// (the design system does not import `Models`).
public enum DSCategory: String, CaseIterable, Sendable {
  case strength
  case metcon
  case engine
}
