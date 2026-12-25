import Foundation
import Models

extension SessionDraft {
  var preview: SessionPreview {
    SessionPreview(
      title: title,
      mode: mode,
      warmUpMinutes: warmUpMinutes,
      blocks: blocks.map {
        SessionPreview.Block(name: $0.template.name, category: $0.template.category, minutes: $0.minutes)
      },
      coolDownMinutes: coolDownMinutes
    )
  }

  /// Stands in for a future workout in the history of a forecast. Never shown or stored.
  func workoutWithoutExercises(at date: Date, contentVersion: String) -> Workout {
    let plan = WorkoutPlan(
      title: title,
      mode: mode,
      position: position,
      warmUp: WorkoutPreparation(minutes: warmUpMinutes, items: []),
      blocks: blocks.map {
        WorkoutBlock(
          templateID: $0.template.id, name: $0.template.name, category: $0.template.category,
          format: $0.template.format, minutes: $0.minutes, rpeCap: 0, items: []
        )
      },
      coolDown: WorkoutPreparation(minutes: coolDownMinutes, items: []),
      contentVersion: contentVersion
    )
    let noID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    return Workout(id: Workout.ID(noID), activity: .training(plan), checkIn: .good, startedAt: date)
  }
}
