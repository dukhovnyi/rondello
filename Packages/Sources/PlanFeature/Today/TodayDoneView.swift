import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11j Finished`: today's session is over. A workout can be rated and looked through.
struct TodayDoneView: View {
  let workout: Workout
  let review: WorkoutReviewModel?
  let onPart: (WorkoutPart) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      DSHeroCard(eyebrow: "Done today", title: title, message: message)
      if let review { WorkoutReviewView(model: review) }
      if let plan = workout.plan {
        DSSectionLabel("What you did")
        WorkoutPlanView(plan: plan, onPart: onPart)
      }
      DSBanner(message: "One workout a day. The next one is ready tomorrow.")
    }
  }

  private var title: LocalizedStringKey {
    if let plan = workout.plan { "\(plan.title)" } else { "Recovery walk" }
  }

  private var message: LocalizedStringKey {
    guard let duration = workout.duration else { return "Closed without an end time." }
    return "\(Duration.seconds(duration).minutesText)"
  }
}

#Preview {
  ScrollView {
    TodayDoneView(workout: .preview, review: WorkoutReviewModel(workout: .preview), onPart: { _ in }).padding()
  }
  .background(Color.ds.bg.canvas)
}
