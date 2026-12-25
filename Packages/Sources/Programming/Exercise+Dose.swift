import Models

extension Exercise {
  var isRun: Bool { patterns == [.mono] && stress.contains(.impact) }

  /// Enough units exist to fill this much time in one round.
  func reaches(_ seconds: Double) -> Bool {
    Double(maxDose) * secondsPerUnit >= seconds
  }

  /// Work time turned into calories, for machines that count them.
  func calories(forSeconds seconds: Double) -> Int? {
    guard let secondsPerCalorie else { return nil }
    let most = Double(maxDose) * secondsPerUnit / secondsPerCalorie
    let exact = seconds / secondsPerCalorie
    // Nobody aims for 51 calories: larger numbers go in fives.
    let round = exact < 20 ? exact.rounded() : (exact / 5).rounded() * 5
    return Int(min(max(round, 1), most))
  }

  /// Work time turned into a round dose.
  func dose(forSeconds seconds: Double) -> Int {
    let units = seconds / secondsPerUnit
    let stepped = Int((units / Double(doseStep)).rounded()) * doseStep
    return min(max(stepped, doseStep), maxDose)
  }
}
