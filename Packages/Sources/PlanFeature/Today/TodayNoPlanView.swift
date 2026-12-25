import DesignSystem
import GymClient
import Models
import SwiftUI

/// Figma `11c Today · First run, no plan yet`.
struct TodayNoPlanView: View {
  let gym: Gym
  let profile: TrainingProfile
  let onBuildPlan: () -> Void
  let onBaselineTests: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      DSHeroCard(
        eyebrow: gym.equipment.count == 1 ? "Gym added · 1 item" : "Gym added · \(gym.equipment.count) items",
        title: "Ready to build your first week",
        message: """
          We use your goal, schedule and \(gym.name) equipment. The plan is built on this phone \
          in a few seconds, no internet needed.
          """
      )
      DSButton("Build my first week", action: onBuildPlan)
      if profile.baseline == .notTested {
        DSSectionLabel("Before you start")
        baselineCard
      }
      DSBanner(message: "No workouts yet. Your stats and records appear in Progress after your first session.")
    }
  }

  private var baselineCard: some View {
    Button(action: onBaselineTests) {
      DSCard(cornerRadius: CGFloat.ds.radius.panel) {
        HStack(spacing: CGFloat.ds.spacing.m) {
          VStack(alignment: .leading, spacing: 2) {
            Text("Log baseline tests")
              .dsTextStyle(.bodyMSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Text("Optional. 3 quick tests make your loads more accurate. Skip them and we start light.")
              .dsTextStyle(.bodyS)
              .foregroundStyle(Color.ds.text.secondary)
              .multilineTextAlignment(.leading)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          DSTag("10 min", kind: .neutral)
            .fixedSize()
        }
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

#Preview {
  ScrollView {
    TodayNoPlanView(gym: .preview, profile: .empty, onBuildPlan: {}, onBaselineTests: {}).padding()
  }
  .background(Color.ds.bg.canvas)
}
