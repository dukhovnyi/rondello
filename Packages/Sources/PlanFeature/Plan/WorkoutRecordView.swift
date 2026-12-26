import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `12c Finished workout`, opened from Plan and from a day with two sessions: what was in it and what the user
/// thought of it. No exercise guides here, only names and doses.
public struct WorkoutRecordView: View {
  private let workout: Workout
  private let isActive: Bool

  public init(workout: Workout, isActive: Bool) {
    self.workout = workout
    self.isActive = isActive
  }

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
        DSHeroCard(
          eyebrow: "\(date)",
          title: "\(workout.title)",
          message: message,
          messageSystemImage: workout.duration == nil ? nil : "clock",
          mark: workout.reactionMark
        )
        if let review = workout.review, review.hasNote { note(review.note) }
        if let plan = workout.plan {
          DSSectionLabel("What you did")
          WorkoutPlanView(plan: plan)
        }
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.s)
    }
    .background(Color.ds.bg.canvas)
    .navigationTitle(Text(workout.startedAt, format: .dateTime.weekday(.abbreviated).day()))
  }

  private func note(_ note: String) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
      DSSectionLabel("What you wrote about this workout")
      Text(verbatim: note.trimmingCharacters(in: .whitespacesAndNewlines))
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.primary)
        .fixedSize(horizontal: false, vertical: true)
        .textSelection(.enabled)
    }
  }

  private var date: String {
    workout.startedAt.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
  }

  private var message: LocalizedStringKey {
    if isActive { return "In progress" }
    guard let summary = workout.timeSummary else { return "Closed without an end time." }
    return "\(summary)"
  }
}

#Preview {
  WorkoutRecordView(workout: .preview, isActive: false)
}
