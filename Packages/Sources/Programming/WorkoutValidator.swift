import Models

/// The last word on every workout, built or edited. Finds problems; never makes a workout harder.
public struct WorkoutValidator: Sendable {
  private let content: TrainingContent

  public init(content: TrainingContent) {
    self.content = content
  }

  /// Empty when the workout is safe to show.
  public func violations(in plan: WorkoutPlan, for request: WorkoutRequest) -> [WorkoutViolation] {
    let constraints = ExerciseConstraints(request: request, content: content)
    var found: [WorkoutViolation] = []

    if plan.blocks.isEmpty { found.append(.noMainPart) }
    let limit = request.profile.schedule.sessionMinutes
    if plan.minutes > limit { found.append(.tooLong(minutes: plan.minutes)) }

    for block in plan.blocks { found += violations(in: block, constraints: constraints) }
    for item in plan.warmUp.items + plan.coolDown.items {
      found += item.exerciseID == nil
        ? violations(inDrill: item, constraints: constraints)
        : violations(inEasyCardio: item, constraints: constraints)
    }

    if let cap = constraints.maxRunSeconds {
      let warmUpRun = (plan.warmUp.items + plan.coolDown.items).reduce(0.0) { sum, item in
        guard let exercise = item.exerciseID.flatMap(content.exercise), exercise.isRun else { return sum }
        return sum + Double(item.amount ?? 0)
      }
      let run = plan.blocks.reduce(warmUpRun) { $0 + $1.runSeconds(content: content) }
      if run > cap { found.append(.tooMuchRunning) }
    }
    return found
  }

  private func violations(in block: WorkoutBlock, constraints: ExerciseConstraints) -> [WorkoutViolation] {
    guard let template = content.template(block.templateID) else { return [.unknownTemplate(block.templateID)] }
    var found: [WorkoutViolation] = []
    if block.items.isEmpty { found.append(.noMainPart) }
    if constraints.bannedFormats.contains(block.format) { found.append(.forbiddenFormat(block.format)) }
    if block.rpeCap > constraints.rpeCap(for: template) { found.append(.rpeTooHigh(template.id)) }
    if let base = template.sets ?? template.rounds {
      let most = min(base, max(2, Int((Double(base) * constraints.maxVolume).rounded())))
      if block.rounds ?? 1 > most { found.append(.tooManyRounds(template.id)) }
    }
    for item in block.items { found += violations(in: item, scheme: block.scheme, constraints: constraints) }
    return found
  }

  private func violations(
    in item: WorkoutItem,
    scheme: [Int]?,
    constraints: ExerciseConstraints
  ) -> [WorkoutViolation] {
    guard let exercise = item.exerciseID.flatMap(content.exercise) else { return [.unknownExercise(item.name)] }
    var found: [WorkoutViolation] = []
    if !constraints.allows(exercise) { found.append(.forbiddenExercise(exercise.id)) }
    let doses = item.amount.map { [$0] } ?? scheme ?? []
    let most = Double(exercise.maxDose) * exercise.secondsPerUnit
    let isDoseValid = !doses.isEmpty && doses.allSatisfy { dose in
      guard dose > 0, let seconds = exercise.seconds(per: item.unit) else { return false }
      return item.unit == exercise.unit ? dose <= exercise.maxDose : Double(dose) * seconds <= most
    }
    if !isDoseValid { found.append(.invalidDose(exercise.id)) }
    return found
  }

  /// Cardio of the warm-up is given in time.
  private func violations(inEasyCardio item: WorkoutItem, constraints: ExerciseConstraints) -> [WorkoutViolation] {
    guard let exercise = item.exerciseID.flatMap(content.exercise) else { return [.unknownExercise(item.name)] }
    var found: [WorkoutViolation] = []
    if !constraints.allows(exercise) { found.append(.forbiddenExercise(exercise.id)) }
    if item.unit != .seconds || item.amount ?? 0 <= 0 { found.append(.invalidDose(exercise.id)) }
    return found
  }

  private func violations(inDrill item: WorkoutItem, constraints: ExerciseConstraints) -> [WorkoutViolation] {
    let isSafe = content.drills.contains {
      $0.name == item.name && $0.stress.isDisjoint(with: constraints.excludedStress)
    }
    return isSafe ? [] : [.forbiddenDrill(item.name)]
  }
}
