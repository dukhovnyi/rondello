import ExerciseLibrary
@testable import PlanFeature
import Testing

@MainActor
struct MovementGlyphTests {
  @Test func everyExerciseAndDrillHasAGlyph() throws {
    let content = try ExerciseLibrary.bundled()
    for id in content.exercises.map(\.id.rawValue) + content.drills.map(\.id) {
      #expect(MovementGlyph.image(id) != nil, "\(id)")
    }
  }

  @Test func anUnknownMovementHasNoGlyph() {
    #expect(MovementGlyph.image("gone") == nil)
  }
}
