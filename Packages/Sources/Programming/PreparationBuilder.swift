import Models

/// Builds the warm-up and the cool-down around the main part.
struct PreparationBuilder {
  let content: TrainingContent
  let constraints: ExerciseConstraints

  /// Lighter sets before the first loaded lift take about this long.
  private static let rampUpSeconds = 120
  /// Mobility takes at most this share of the warm-up; easy cardio gets the rest.
  private static let mobilityShare = 0.45

  func warmUp(minutes: Int, blocks: [WorkoutBlock], filler: inout SlotFiller) -> WorkoutPreparation {
    let rampUp = rampUp(for: blocks)
    let total = minutes * 60 - (rampUp == nil ? 0 : Self.rampUpSeconds)
    let mobility = pick(.warmUp, seconds: Int(Double(total) * Self.mobilityShare), blocks: blocks, filler: &filler)
    let left = total - mobility.reduce(0) { $0 + $1.seconds }
    let cardio = filler.easyCardio(seconds: Double(left / 30 * 30))
    return WorkoutPreparation(
      minutes: minutes,
      items: (cardio.map { [$0] } ?? []) + mobility.map(\.item),
      rampUp: rampUp
    )
  }

  func coolDown(minutes: Int, blocks: [WorkoutBlock], filler: inout SlotFiller) -> WorkoutPreparation {
    let drills = pick(.coolDown, seconds: minutes * 60, blocks: blocks, filler: &filler)
    return WorkoutPreparation(minutes: minutes, items: drills.map(\.item))
  }

  private func rampUp(for blocks: [WorkoutBlock]) -> String? {
    guard let first = blocks.first, first.category == .strength,
      let id = first.items.first?.exerciseID, let exercise = content.exercise(id), exercise.loadable
    else { return nil }
    return exercise.name
  }

  private func pick(
    _ phase: Drill.Phase,
    seconds: Int,
    blocks: [WorkoutBlock],
    filler: inout SlotFiller
  ) -> [Drill] {
    let patterns = blocks.flatMap(\.items).compactMap(\.exerciseID).compactMap(content.exercise)
      .reduce(into: Set<MovementPattern>()) { $0.formUnion($1.patterns) }
    let safe = filler.shuffled(
      content.drills.filter { $0.phase == phase && $0.stress.isDisjoint(with: constraints.excludedStress) }
    )
    let matching = safe.filter { !$0.patterns.isDisjoint(with: patterns) }
    // Drills without patterns suit any session. In the cool-down they come last (breathing).
    let general = safe.filter { $0.patterns.isEmpty }
    let others = safe.filter { !$0.patterns.isEmpty && $0.patterns.isDisjoint(with: patterns) }

    var left = seconds - (phase == .coolDown ? general.reduce(0) { $0 + $1.seconds } : 0)
    var picked: [Drill] = []
    for drill in matching + (phase == .warmUp ? general : []) + others where drill.seconds <= left {
      picked.append(drill)
      left -= drill.seconds
    }
    return picked + (phase == .coolDown ? general : [])
  }
}

private extension Drill {
  var item: WorkoutItem { WorkoutItem(name: name, amount: seconds, unit: .seconds) }
}
