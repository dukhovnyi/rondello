/// User-declared limitations. The plan validator maps areas to excluded movement patterns.
public struct Limitations: Hashable, Codable, Sendable {
  /// Empty means "none".
  public var areas: Set<BodyArea>
  public var notes: String

  public init(areas: Set<BodyArea> = [], notes: String = "") {
    self.areas = areas
    self.notes = notes
  }

  public static let none = Limitations()

  public var hasNone: Bool { areas.isEmpty }

  public mutating func toggle(_ area: BodyArea) {
    if areas.contains(area) { areas.remove(area) } else { areas.insert(area) }
  }

  public mutating func selectNone() {
    areas = []
  }
}
