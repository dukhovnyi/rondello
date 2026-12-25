import Models

extension WorkoutPlan {
  public static let mock = WorkoutPlan(
    title: "Legs",
    mode: .standard,
    position: SessionPosition(queue: "hybrid-3", index: 0),
    warmUp: WorkoutPreparation(
      minutes: 8, items: [WorkoutItem(exerciseID: "row_erg", name: "Row", amount: 240, unit: .seconds)]
    ),
    blocks: [
      WorkoutBlock(
        templateID: "str_squat", name: "Squat strength", category: .strength, format: .sets, minutes: 18,
        rounds: 5, restSeconds: 120, rpeCap: 8,
        items: [WorkoutItem(exerciseID: "back_squat", name: "Back squat", amount: 5, unit: .reps)]
      )
    ],
    coolDown: WorkoutPreparation(
      minutes: 5, items: [WorkoutItem(name: "Slow breathing", amount: 60, unit: .seconds)]
    ),
    contentVersion: "test"
  )
}

extension SessionPreview {
  public static let mock = SessionPreview(
    title: "Legs",
    mode: .standard,
    warmUpMinutes: 8,
    blocks: [Block(name: "Squat strength", category: .strength, minutes: 18)],
    coolDownMinutes: 5
  )
}
