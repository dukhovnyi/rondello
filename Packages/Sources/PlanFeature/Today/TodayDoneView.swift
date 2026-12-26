import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11p Finished, one more is possible`: today's first session is over.
/// A workout can be rated and looked through.
struct TodayDoneView: View {
  let workout: Workout
  let review: WorkoutReviewModel?
  var onReviewResized: (CGFloat) -> Void = { _ in }
  let onPart: (WorkoutPart) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      DSHeroCard(
        eyebrow: "Done today",
        title: "\(workout.title)",
        message: "\(workout.timeSummary ?? "")",
        messageSystemImage: "clock"
      )
      DSBanner("Time to rest", message: "The next workout is ready tomorrow.")
      if let plan = workout.plan {
        DSSectionLabel("What you did")
        if let review { WorkoutReviewView(model: review, onResized: onReviewResized) }
        WorkoutPlanView(plan: plan, onPart: onPart)
      }
    }
  }
}

#Preview {
  ScrollView {
    TodayDoneView(workout: .preview, review: WorkoutReviewModel(workout: .preview), onPart: { _ in }).padding()
  }
  .background(Color.ds.bg.canvas)
}
