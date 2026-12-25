import Models

extension WorkoutBlock {
  /// Seconds of running in the whole block. An AMRAP counts the rounds its time allows.
  func runSeconds(content: TrainingContent) -> Double {
    var run = 0.0
    var round = 0.0
    for item in items {
      guard let id = item.exerciseID, let exercise = content.exercise(id), let amount = item.amount,
        let secondsPerUnit = exercise.seconds(per: item.unit)
      else { continue }
      let seconds = Double(amount) * secondsPerUnit
      round += seconds
      if exercise.isRun { run += seconds }
    }
    if format == .amrap { return round > 0 ? run / round * Double(minutes) * 60 : 0 }
    return run * Double(rounds ?? 1)
  }
}
