import Foundation
import Models

/// Fixed samples for SwiftUI previews. Tests use `TestSupport`'s `.mock`.
extension Workout {
  public static let preview = Workout(
    id: ID(UUID(uuidString: "5B1E5C2A-3D4F-4A6B-8C9D-1E2F3A4B5C6D")!),  // preview-only literal
    activity: .training(.preview),
    checkIn: .good,
    startedAt: Date()
  )
}

extension WorkoutPlan {
  public static let preview = WorkoutPlan(
    title: "Legs & Metcon",
    mode: .standard,
    position: SessionPosition(queue: "hybrid-3", index: 0),
    warmUp: WorkoutPreparation(
      minutes: 9,
      items: [
        WorkoutItem(exerciseID: "row_erg", name: "Row", amount: 240, unit: .seconds),
        WorkoutItem(name: "Hip circles", amount: 45, unit: .seconds),
      ],
      rampUp: "Back squat"
    ),
    blocks: [
      WorkoutBlock(
        templateID: "str_squat", name: "Squat strength", category: .strength, format: .sets, minutes: 18,
        rounds: 5, restSeconds: 120, rpeCap: 8,
        items: [WorkoutItem(exerciseID: "back_squat", name: "Back squat", amount: 5, unit: .reps)]
      ),
      WorkoutBlock(
        templateID: "amrap_12_triplet", name: "AMRAP 12", category: .metcon, format: .amrap, minutes: 12, rpeCap: 8,
        items: [
          WorkoutItem(exerciseID: "row_erg", name: "Row", amount: 250, unit: .meters),
          WorkoutItem(exerciseID: "wall_ball_shot", name: "Wall ball shot", amount: 15, unit: .reps),
          WorkoutItem(exerciseID: "push_up", name: "Push-up", amount: 10, unit: .reps),
        ]
      ),
    ],
    coolDown: WorkoutPreparation(
      minutes: 5, items: [WorkoutItem(name: "Standing quad stretch", amount: 60, unit: .seconds)]
    ),
    contentVersion: "preview"
  )
}

extension SessionPreview {
  public static let preview = SessionPreview(
    title: "Legs & Metcon",
    mode: .standard,
    warmUpMinutes: 9,
    blocks: [
      Block(name: "Squat strength", category: .strength, minutes: 18),
      Block(name: "AMRAP 12", category: .metcon, minutes: 12),
    ],
    coolDownMinutes: 5
  )
}
