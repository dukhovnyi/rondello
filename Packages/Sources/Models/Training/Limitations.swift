/// User-declared limitations. The plan validator maps areas to excluded movement patterns.
public struct Limitations: Hashable, Codable, Sendable {
  /// Empty means "none".
  public var areas: Set<BodyArea>
  /// The shoulder tolerates everything but overhead presses and hanging. Means nothing without `.shoulder`.
  public var shoulderOverheadOnly: Bool
  public var notes: String

  public init(areas: Set<BodyArea> = [], shoulderOverheadOnly: Bool = false, notes: String = "") {
    self.areas = areas
    self.shoulderOverheadOnly = shoulderOverheadOnly
    self.notes = notes
  }

  public static let none = Limitations()

  public var hasNone: Bool { areas.isEmpty }

  public mutating func toggle(_ area: BodyArea) {
    if areas.contains(area) { areas.remove(area) } else { areas.insert(area) }
    // Picking the shoulder again starts from the stricter answer.
    if area == .shoulder { shoulderOverheadOnly = false }
  }

  public mutating func selectNone() {
    areas = []
    shoulderOverheadOnly = false
  }
}
