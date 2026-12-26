import DesignSystem
import GymClient
import Models
import SwiftUI

/// Figma `11q` and, in return mode, `11q.1`: rest is the main action, a light session is possible.
struct TrainAgainView: View {
  let model: CheckInModel

  var body: some View {
    if model.session == .walk {
      DSStepScreen(
        eyebrow: "Easing back in",
        title: "Better to rest today",
        subtitle: "In your first weeks back we build one workout a day. Your muscles and joints need the time.",
        titleStyle: .display3
      ) {
        DSBanner("Still want to move?", message: "An easy walk is fine and counts as recovery.")
      } footer: {
        actions("Go for a walk")
      }
    } else {
      DSStepScreen(
        eyebrow: "Second workout",
        title: "Train again today?",
        subtitle: "Rest is the better choice: you get stronger while you recover.",
        titleStyle: .display3
      ) {
        DSBanner(
          "The second one is short and easy",
          message: "About 25 min, light effort, nothing heavy. Your plan stays the same.",
          kind: .warning
        )
      } footer: {
        actions("Do an easy workout")
      }
    }
  }

  @ViewBuilder private func actions(_ trainAgain: LocalizedStringKey) -> some View {
    DSButton("Rest today", trailingSystemImage: nil) { model.restButtonTapped() }
    DSButton(trainAgain, variant: .outline, trailingSystemImage: "arrow.right") { model.trainAgainButtonTapped() }
  }
}

#Preview("Second workout") {
  TrainAgainView(model: CheckInModel(gymID: Gym.preview.id, session: .easyWorkout))
}

#Preview("Easing back in") {
  TrainAgainView(model: CheckInModel(gymID: Gym.preview.id, session: .walk))
}
