import Models
import Tagged

/// Fills slots with exercises the constraints allow, preferring ones not used lately.
struct SlotFiller {
  private let content: TrainingContent
  private let constraints: ExerciseConstraints
  private var generator: SeededGenerator
  /// How often an exercise appeared recently; today's uses count more.
  private var uses: [Exercise.ID: Int] = [:]
  private var usedToday: Set<Exercise.ID> = []
  private var runSeconds = 0.0

  static let replacedStrengthName = "Strength"

  /// Turns the reps of a strength slot into time for exercises measured in seconds or metres.
  private static let secondsPerStrengthRep = 3.0

  init(content: TrainingContent, constraints: ExerciseConstraints, recent: [Workout], seed: UInt64) {
    self.content = content
    self.constraints = constraints
    generator = SeededGenerator(seed: seed)
    for workout in recent {
      for id in workout.plan?.blocks.flatMap(\.items).compactMap(\.exerciseID) ?? [] {
        uses[id, default: 0] += 1
      }
    }
  }

  /// `nil` when no slot of the block can be filled.
  mutating func fill(_ draft: BlockDraft) -> WorkoutBlock? {
    let template = draft.template
    var items: [WorkoutItem] = []
    var usedInBlock: Set<Exercise.ID> = []
    var isAsPlanned = true
    for slot in template.slots {
      let need = SlotNeed(slot: slot, draft: draft)
      // Nothing fits even after widening: leave the slot out.
      guard let exercise = pick(need, usedInBlock: usedInBlock) else {
        isAsPlanned = false
        continue
      }
      // Conditioning on a machine is counted in calories, longer engine work in metres.
      let calories = template.category == .metcon ? exercise.calories(forSeconds: need.workSeconds) : nil
      items.append(
        WorkoutItem(
          exerciseID: exercise.id,
          name: exercise.name,
          amount: calories ?? amount(of: exercise, for: need),
          unit: calories == nil ? exercise.unit : .calories
        )
      )
      if exercise.patterns.isDisjoint(with: slot.patterns) { isAsPlanned = false }
      usedInBlock.insert(exercise.id)
      usedToday.insert(exercise.id)
      uses[exercise.id, default: 0] += 3
      if exercise.isRun { runSeconds += blockSeconds(of: exercise, for: need) }
    }
    guard !items.isEmpty else { return nil }
    return WorkoutBlock(
      templateID: template.id,
      // "Squat strength" without a squat, or "Press and pull" without a press, would be a lie.
      name: isAsPlanned || template.category != .strength ? template.name : Self.replacedStrengthName,
      category: template.category,
      format: template.format,
      minutes: draft.minutes,
      rounds: draft.rounds,
      scheme: draft.scheme,
      restSeconds: draft.restSeconds,
      rpeCap: constraints.rpeCap(for: template),
      items: items
    )
  }

  /// Easy cardio for the warm-up, on a machine of today's session if there is one.
  mutating func easyCardio(seconds: Double) -> WorkoutItem? {
    let options = content.exercises.filter {
      $0.patterns == [.mono] && constraints.allows($0) && $0.reaches(seconds)
        && (!$0.isRun || runSeconds + seconds <= constraints.maxRunSeconds ?? .infinity)
    }
    let main = options.filter { !$0.fallbackOnly }
    let today = options.filter { usedToday.contains($0.id) }
    let pool = [today, main, options].first { !$0.isEmpty } ?? []
    guard let exercise = pool.randomElement(using: &generator) else { return nil }
    if exercise.isRun { runSeconds += seconds }
    // Time, not distance or calories: a number to reach would invite going hard.
    return WorkoutItem(exerciseID: exercise.id, name: exercise.name, amount: Int(seconds), unit: .seconds)
  }

  mutating func shuffled(_ drills: [Drill]) -> [Drill] {
    drills.shuffled(using: &generator)
  }

  // MARK: Choice

  private mutating func pick(_ need: SlotNeed, usedInBlock: Set<Exercise.ID>) -> Exercise? {
    let slot = need.slot
    let allowed = content.exercises.filter { isUsable($0, for: need) }
    let fresh = allowed.filter { !usedInBlock.contains($0.id) }
    // Cyclic work may repeat (a run between stations); anything else appears once per block.
    let repeatable = slot.patterns == [.mono] ? allowed : fresh

    if let options = slot.anyOf {
      let fitting = repeatable.filter { options.contains($0.id) }
      let pools = [
        fitting.filter { !$0.fallbackOnly && !usedInBlock.contains($0.id) },
        fitting.filter { !$0.fallbackOnly },
        fitting,
      ]
      if let pool = pools.first(where: { !$0.isEmpty }) { return leastUsed(pool) }
    }
    for id in slot.prefer {
      if let exercise = repeatable.first(where: { $0.id == id }) { return exercise }
    }

    let family = content.patternFamilies
      .filter { !$0.isDisjoint(with: slot.patterns) }
      .reduce(slot.patterns) { $0.union($1) }
    let exact = repeatable.filter { !$0.patterns.isDisjoint(with: slot.patterns) }
    let near = fresh.filter { !$0.patterns.isDisjoint(with: family) }
    let hasRole = { (exercise: Exercise) in exercise.roles.contains(slot.role) }

    // From the best match to the loosest one.
    var passes: [[Exercise]] = [
      exact.filter { hasRole($0) && !$0.fallbackOnly && !usedInBlock.contains($0.id) },
      exact.filter { hasRole($0) && !$0.fallbackOnly },
      near.filter { hasRole($0) && !$0.fallbackOnly },
      exact.filter(hasRole),
      near.filter(hasRole),
      exact,
      near,
      fresh.filter(hasRole),
    ]
    // Strength needs a load: an unloaded bridge is not a deadlift while there are dumbbells around.
    if slot.role == .strength {
      passes.insert(exact.filter { hasRole($0) && $0.loadable && !$0.fallbackOnly }, at: 0)
    }
    return passes.first { !$0.isEmpty }.flatMap { leastUsed($0) }
  }

  private mutating func leastUsed(_ pool: [Exercise]) -> Exercise? {
    let fewest = pool.map { uses[$0.id, default: 0] }.min() ?? 0
    return pool.filter { uses[$0.id, default: 0] == fewest }.randomElement(using: &generator)
  }

  private func isUsable(_ exercise: Exercise, for need: SlotNeed) -> Bool {
    guard constraints.allows(exercise) else { return false }
    if let scheme = need.scheme {
      return exercise.unit == .reps && exercise.maxDose >= scheme.max() ?? 0
    }
    // Long cyclic work needs an exercise that can last that long.
    if need.slot.patterns == [.mono], !exercise.reaches(need.workSeconds) { return false }
    if exercise.isRun, let cap = constraints.maxRunSeconds {
      return runSeconds + blockSeconds(of: exercise, for: need) <= cap
    }
    return true
  }

  // MARK: Dose

  private func amount(of exercise: Exercise, for need: SlotNeed) -> Int? {
    if need.scheme != nil { return nil }
    guard let reps = need.slot.reps else { return exercise.dose(forSeconds: need.workSeconds) }
    // Carries and holds of a strength block have a time of their own.
    if exercise.unit != .reps, need.workSeconds > 0 { return exercise.dose(forSeconds: need.workSeconds) }
    if let strengthReps = exercise.strengthReps { return min(strengthReps, exercise.maxDose) }
    if exercise.unit == .reps { return min(reps, exercise.maxDose) }
    return exercise.dose(forSeconds: Double(reps) * Self.secondsPerStrengthRep)
  }

  private func blockSeconds(of exercise: Exercise, for need: SlotNeed) -> Double {
    if let amrapSeconds = need.amrapSeconds { return amrapSeconds }
    return Double(amount(of: exercise, for: need) ?? 0) * exercise.secondsPerUnit * Double(need.rounds)
  }
}
