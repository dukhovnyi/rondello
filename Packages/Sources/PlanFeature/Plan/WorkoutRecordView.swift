import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Opened from Plan: what was in a started workout. No exercise guides here, only names and doses.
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
        DSHeroCard(eyebrow: "\(date)", title: title, message: message)
        if let plan = workout.plan { WorkoutPlanView(plan: plan) }
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.s)
    }
    .background(Color.ds.bg.canvas)
  }

  private var date: String {
    workout.startedAt.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))
  }

  private var title: LocalizedStringKey {
    if let plan = workout.plan { "\(plan.title)" } else { "Recovery walk" }
  }

  private var message: LocalizedStringKey {
    if isActive { return "In progress" }
    guard let duration = workout.duration else { return "Closed without an end time." }
    return "\(Duration.seconds(duration).minutesText)"
  }
}

#Preview {
  WorkoutRecordView(workout: .preview, isActive: false)
}
