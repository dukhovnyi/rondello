import DesignSystem
import Models
import SwiftUI

/// Figma `11b Today · First run, no gym`.
struct TodayNoGymView: View {
  let profile: TrainingProfile
  let isSaving: Bool
  let onAddGym: () -> Void
  let onWithoutGym: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
      DSHeroCard(
        eyebrow: "Welcome to Rondello",
        title: "Where do you train?",
        message: "Your plan is built from the equipment you actually have. Adding a gym takes about 2 minutes."
      )
      DSButton("Add your gym", action: onAddGym)
        .disabled(isSaving)
      DSButton(
        "No gym? Use bodyweight & running",
        variant: .ghost,
        size: .small,
        trailingSystemImage: nil,
        action: onWithoutGym
      )
      .disabled(isSaving)
      .frame(maxWidth: .infinity)
      DSSectionLabel("Getting started")
      DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
        VStack(spacing: 0) {
          DSChecklistRow(
            1,
            title: "Goal & schedule",
            detail: "\(profile.goalAndDaysSummary)",
            status: .done,
            showsDivider: false
          )
          DSChecklistRow(2, title: "Add your gym", detail: "Tick the equipment you have", status: .current)
          DSChecklistRow(
            3,
            title: "Baseline tests",
            detail: "Optional · then your first week is ready",
            status: profile.baseline == .notTested ? .upcoming : .done
          )
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    TodayNoGymView(profile: .empty, isSaving: false, onAddGym: {}, onWithoutGym: {}).padding()
  }
  .background(Color.ds.bg.canvas)
}
