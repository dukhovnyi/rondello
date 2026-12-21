import Models

extension TrainingProfile {
  /// A fully answered profile.
  public static let mock = TrainingProfile(
    goal: .hybrid,
    experience: .some,
    breakLength: .overTwoYears,
    schedule: TrainingSchedule(daysPerWeek: 4, sessionMinutes: 60, preferredDays: [.monday, .tuesday, .thursday, .saturday]),
    limitations: Limitations(areas: [.lowerBack, .knee], notes: "Old disc issue"),
    baseline: BaselineTests(gobletSquatKg: 16, row500mSeconds: 125, pushUps: 18)
  )
}
