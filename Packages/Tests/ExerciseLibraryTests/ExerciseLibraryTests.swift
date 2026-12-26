import ExerciseLibrary
import Foundation
import Models
import Testing

struct ExerciseLibraryTests {
  let content: TrainingContent

  init() throws {
    content = try ExerciseLibrary.bundled()
  }

  @Test func idsAreUnique() {
    #expect(Set(content.exercises.map(\.id)).count == content.exercises.count)
    #expect(Set(content.templates.map(\.id)).count == content.templates.count)
    #expect(Set(content.drills.map(\.id)).count == content.drills.count)
    #expect(Set(content.drills.map(\.name)).count == content.drills.count)
  }

  @Test func everyReferenceExists() {
    let exercises = Set(content.exercises.map(\.id))
    let templates = Set(content.templates.map(\.id))
    for template in content.templates {
      for slot in template.slots {
        #expect(exercises.isSuperset(of: slot.prefer + (slot.anyOf ?? [])), "\(template.id)")
      }
      #expect(templates.isSuperset(of: (template.replaces ?? []) + (template.fallbackFor ?? [])), "\(template.id)")
    }
    for week in content.weeks { #expect(templates.isSuperset(of: week.sessions.joined())) }
    for week in content.returnMode.weeks { #expect(templates.isSuperset(of: week.sessions.joined())) }
    #expect(templates.isSuperset(of: content.sessionRules.fillers))
    #expect(templates.isSuperset(of: content.sessionRules.notGreat.templates))
    #expect(exercises.isSuperset(of: content.returnMode.excludedExercises))
  }

  @Test func equipmentOptionsOfAnExerciseDiffer() {
    for exercise in content.exercises {
      let options = exercise.requiresAnyOf.map { Set($0) }
      #expect(Set(options).count == options.count, "\(exercise.id)")
    }
  }

  @Test func everyExerciseHasASubstitutionWithoutSpecialEquipment() {
    let common: Set<Equipment> = [.runningRoute, .dumbbells, .freeWall]
    for exercise in content.exercises {
      let alternatives = content.substitutions.first { $0.exercise == exercise.id }?.alternatives ?? []
      #expect(!alternatives.contains(exercise.id), "\(exercise.id)")
      #expect(alternatives.contains { content.exercise($0)?.isAvailable(with: common) == true }, "\(exercise.id)")
    }
  }

  @Test func everyBodyAreaExcludesSomething() {
    #expect(Set(content.limitations.keys) == Set(BodyArea.allCases.map(\.rawValue)))
    for area in BodyArea.allCases {
      let excluded = content.excludedStress(for: [area])
      #expect(content.exercises.contains { !$0.stress.isDisjoint(with: excluded) }, "\(area)")
    }
  }

  /// Two slots after the same exercise could leave one of them empty. Machines may repeat.
  @Test func slotsMadeForExactExercisesDoNotCompete() {
    for template in content.templates {
      let options = template.slots.filter { $0.patterns != [.mono] }.compactMap(\.anyOf)
      #expect(Set(options.joined()).count == options.joined().count, "\(template.id)")
      for slot in template.slots {
        for exercise in (slot.anyOf ?? []).compactMap(content.exercise) {
          #expect(!exercise.patterns.isDisjoint(with: slot.patterns), "\(exercise.id) in \(template.id)")
        }
      }
    }
  }

  @Test func overheadOnlyShoulderIsMilderThanTheFullLimit() {
    let full = content.excludedStress(for: Limitations(areas: [.shoulder]))
    let overhead = content.excludedStress(for: Limitations(areas: [.shoulder], shoulderOverheadOnly: true))
    let left = { (excluded: Set<StressTag>) in
      Set(content.exercises.filter { $0.stress.isDisjoint(with: excluded) }.map(\.id))
    }
    #expect(left(overhead).isStrictSuperset(of: left(full)))
    #expect(content.exercises.allSatisfy { !$0.stress.contains(.overheadPress) || !left(overhead).contains($0.id) })
    // Vertical presses are exactly what it is about.
    let presses = content.exercises.filter { $0.patterns.contains(.pushVertical) }
    #expect(presses.allSatisfy { !left(overhead).contains($0.id) })
  }

  @Test func schemesAndTimingCoverWhatTheAppOffers() {
    for goal in TrainingGoal.allCases {
      #expect(content.weeks.contains { $0.goal == goal && $0.daysPerWeek == 2 }, "\(goal)")
    }
    #expect(content.sessionRules.timing.map(\.sessionMinutes) == TrainingSchedule.sessionMinutesOptions)
  }

  @Test func dosesArePositive() {
    for exercise in content.exercises {
      #expect(exercise.secondsPerUnit > 0 && exercise.doseStep > 0 && exercise.maxDose >= exercise.doseStep, "\(exercise.id)")
      #expect((1...3).contains(exercise.level), "\(exercise.id)")
    }
  }

  @Test func everyMovementHasAShortDescription() {
    let summaries = content.exercises.map { ($0.id.rawValue, $0.summary) } + content.drills.map { ($0.id, $0.summary) }
    for (id, summary) in summaries {
      #expect((20...140).contains(summary.count), "\(id)")
      #expect(summary.hasSuffix("."), "\(id)")
    }
    #expect(Set(summaries.map(\.0)).count == summaries.count, "An exercise and a drill would share a glyph")
  }

  @Test func everyMovementHasAGuide() {
    let guides = content.exercises.map { ($0.id.rawValue, $0.guide) } + content.drills.map { ($0.id, $0.guide) }
    for (id, guide) in guides {
      #expect((3...5).contains(guide.steps.count), "\(id)")
      #expect((2...4).contains(guide.mistakes.count), "\(id)")
      #expect(guide.easier != nil, "\(id)")
      for text in guide.steps + [guide.standard, guide.easier].compactMap({ $0 }) {
        #expect(text.hasSuffix(".") && text.count <= 140, "\(id): \(text)")
      }
      #expect(guide.mistakes.allSatisfy { !$0.isEmpty && !$0.hasSuffix(".") }, "\(id)")
    }
  }

  /// Engine work is measured by the machine or the clock; everything else says what counts.
  @Test func everyCountedExerciseHasAStandard() {
    for exercise in content.exercises where exercise.unit == .reps || !exercise.patterns.contains(.mono) {
      #expect(exercise.guide.standard != nil, "\(exercise.id)")
    }
  }

  @Test func equipmentFollowsTheGym() throws {
    let bench = try #require(content.info(for: WorkoutItem(exerciseID: "incline_push_up", name: "", amount: 5, unit: .reps)))
    #expect(bench.equipment(in: [.bench, .rower]) == [.bench])
    #expect(bench.equipment(in: []) == [.plyoBox])
    let squat = try #require(content.info(for: WorkoutItem(exerciseID: "air_squat", name: "", amount: 5, unit: .reps)))
    #expect(squat.equipment(in: [.bench]).isEmpty)
  }

  @Test func infoIsFoundForExercisesAndDrills() throws {
    let squat = content.info(for: WorkoutItem(exerciseID: "back_squat", name: "Old name", amount: 5, unit: .reps))
    #expect(squat?.id == "back_squat")
    let drill = try #require(content.drills.first)
    #expect(content.info(for: WorkoutItem(name: drill.name, amount: 45, unit: .seconds))?.id == drill.id)
    #expect(content.info(for: WorkoutItem(exerciseID: "gone", name: drill.name, amount: 5, unit: .reps)) == nil)
    #expect(content.info(for: WorkoutItem(name: "Gone", amount: 5, unit: .seconds)) == nil)
  }

  /// Trademarks stay out of everything the user can read.
  @Test func namesAvoidTrademarks() {
    let names = content.exercises.map(\.name) + content.templates.map(\.name) + content.drills.map(\.name)
      + content.exercises.map(\.summary) + content.drills.map(\.summary)
      + (content.exercises.map(\.guide) + content.drills.map(\.guide)).flatMap {
        $0.steps + $0.mistakes + [$0.standard, $0.easier].compactMap { $0 }
      }
    for name in names {
      #expect(!name.localizedCaseInsensitiveContains("crossfit") && !name.localizedCaseInsensitiveContains("hyrox"))
    }
  }

  @Test func anotherSchemaIsRejected() throws {
    let url = try #require(ExerciseLibrary.contentURL)
    let text = try String(contentsOf: url, encoding: .utf8)
      .replacingOccurrences(of: "\"schemaVersion\": 2", with: "\"schemaVersion\": 99")
    #expect(throws: ExerciseLibraryError.unsupportedSchema(99)) {
      try ExerciseLibrary.decode(Data(text.utf8))
    }
  }
}
