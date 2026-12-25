/// How to do one line of a workout: an exercise or a drill.
public struct MovementInfo: Identifiable, Hashable, Sendable {
  /// ID of the exercise or drill. The glyph is named after it.
  public let id: String
  /// One or two short sentences.
  public let summary: String
  public let guide: MovementGuide
  /// Empty for drills.
  public let patterns: Set<MovementPattern>
  /// Any inner list is enough. Empty means no equipment.
  public let equipmentOptions: [[Equipment]]

  public init(
    id: String,
    summary: String,
    guide: MovementGuide,
    patterns: Set<MovementPattern> = [],
    equipmentOptions: [[Equipment]] = []
  ) {
    self.id = id
    self.summary = summary
    self.guide = guide
    self.patterns = patterns
    self.equipmentOptions = equipmentOptions
  }

  init(_ exercise: Exercise) {
    self.init(
      id: exercise.id.rawValue,
      summary: exercise.summary,
      guide: exercise.guide,
      patterns: exercise.patterns,
      equipmentOptions: exercise.requiresAnyOf
    )
  }

  init(_ drill: Drill) {
    self.init(id: drill.id, summary: drill.summary, guide: drill.guide)
  }

  /// What to use in a gym with `equipment`: the first option it has, or the first option of all.
  public func equipment(in equipment: Set<Equipment>) -> [Equipment] {
    equipmentOptions.first { equipment.isSuperset(of: $0) } ?? equipmentOptions.first ?? []
  }
}
