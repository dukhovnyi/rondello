import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Pinned under a workout in progress. Finish is the main action only when no block is left to do.
struct TodayFinishBar: View {
  let workout: Workout
  let canCancel: Bool
  let onFinish: () -> Void
  let onCancelStart: () -> Void

  var body: some View {
    TodayBottomBar(bottomPadding: canCancel ? CGFloat.ds.spacing.xs : CGFloat.ds.spacing.m) {
      if let plan = workout.plan {
        let hasBlocksLeft = workout.progress.currentPart(of: plan.parts.count) != nil
        DSButton(
          "Finish workout",
          variant: hasBlocksLeft ? .outline : .primary,
          trailingSystemImage: hasBlocksLeft ? nil : "arrow.right",
          action: onFinish
        )
      } else {
        DSButton("Finish walk", action: onFinish)
      }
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
}

#Preview {
  TodayFinishBar(workout: .preview, canCancel: true, onFinish: {}, onCancelStart: {})
}
