import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11h Workout in progress` and `11m Recovery walk in progress`.
struct TodayActiveView: View {
  let workout: Workout
  let canCancel: Bool
  let onPart: (WorkoutPart) -> Void
  let onFinish: () -> Void
  let onCancelStart: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      let time = workout.startedAt.formatted(date: .omitted, time: .shortened)
      switch workout.activity {
      case let .training(plan):
        DSHeroCard(
          eyebrow: "In progress · since \(time)",
          title: "\(plan.title)",
          message: "\(summary(of: plan))"
        )
        WorkoutPlanView(plan: plan, onPart: onPart)
      case let .recoveryWalk(minutes):
        DSHeroCard(
          eyebrow: "In progress · since \(time)",
          title: "Recovery walk",
          message: "About \(minutes) min, easy pace"
        )
        DSBanner(message: "Stop and rest if you feel worse. If it doesn't pass, talk to a doctor.")
      }
      DSButton("Finish", trailingSystemImage: "checkmark", action: onFinish)
      if canCancel {
        Button(action: onCancelStart) {
          Text("Started by accident? Cancel")
            .dsTextStyle(.bodyMSemibold)
            .foregroundStyle(Color.ds.text.secondary)
            .frame(maxWidth: .infinity, minHeight: CGFloat.ds.size.hitTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      }
    }
  }

  private func summary(of plan: WorkoutPlan) -> String {
    if plan.mode == .light { return String(localized: "\(plan.minutes) min · short and easy for today") }
    if workout.checkIn.feeling == .okay { return String(localized: "\(plan.minutes) min · eased for today") }
    if plan.mode == .returning { return String(localized: "\(plan.minutes) min · easing back in") }
    return String(localized: "\(plan.minutes) min in total")
  }
}

#Preview {
  ScrollView {
    TodayActiveView(workout: .preview, canCancel: true, onPart: { _ in }, onFinish: {}, onCancelStart: {}).padding()
  }
  .background(Color.ds.bg.canvas)
}
