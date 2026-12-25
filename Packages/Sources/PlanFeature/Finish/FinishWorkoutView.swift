import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11i Finish workout?`.
struct FinishWorkoutView: View {
  let model: FinishWorkoutModel

  var body: some View {
    DSStepScreen(
      title: model.workout.plan == nil ? "Finish the walk?" : "Finish workout?",
      titleStyle: .display3
    ) {
      DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
        VStack(spacing: 0) {
          DSListRow("Started", value: time(model.workout.startedAt), showsDivider: false)
          DSListRow("Finished", value: time(model.endedAt))
          DSListRow("Duration", value: model.duration.minutesText)
        }
      }
      if model.saveFailed {
        DSBanner("Couldn't save", message: "Your workout is still open. Please try again.", kind: .warning)
      }
    } footer: {
      DSButton("Finish", trailingSystemImage: "checkmark") { Task { await model.finishButtonTapped() } }
        .disabled(model.isSaving)
      DSButton("Keep training", variant: .ghost, trailingSystemImage: nil) { model.keepTrainingButtonTapped() }
        .disabled(model.isSaving)
    }
    .presentationDetents([.medium, .large])
    .presentationDragIndicator(.visible)
  }

  private func time(_ date: Date) -> String {
    date.formatted(date: .omitted, time: .shortened)
  }
}

#Preview {
  FinishWorkoutView(model: FinishWorkoutModel(workout: .preview))
}
