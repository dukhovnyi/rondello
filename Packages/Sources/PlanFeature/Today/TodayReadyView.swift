import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11d Ready to start`, with `11k`'s note when the previous workout was never finished.
struct TodayReadyView: View {
  let session: SessionPreview
  let previous: Workout?
  let showsBaselineCard: Bool
  let onStart: () -> Void
  let onBaselineTests: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      if previous != nil {
        DSBanner(
          "Your last workout was closed",
          message: "You didn't tap Finish, so it has no end time or results. It still counts as done."
        )
      }
      DSHeroCard(
        eyebrow: session.mode == .returning ? "Next workout · easing back in" : "Next workout",
        title: "\(session.title)",
        message: "About \(session.minutes) min in total"
      )
      DSButton("Start workout", action: onStart)
      DSSectionLabel("Exercises are picked when you start")
      DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
        VStack(spacing: 0) {
          DSListRow("Warm-up", value: minutes(session.warmUpMinutes), showsDivider: false)
          ForEach(Array(session.blocks.enumerated()), id: \.offset) { _, block in
            DSListRow("\(block.name)", value: minutes(block.minutes))
          }
          DSListRow("Cool-down", value: minutes(session.coolDownMinutes))
        }
      }
      if showsBaselineCard { baselineCard }
    }
  }

  private func minutes(_ count: Int) -> String {
    String(localized: "\(count) min")
  }

  private var baselineCard: some View {
    Button(action: onBaselineTests) {
      DSCard(cornerRadius: CGFloat.ds.radius.panel) {
        HStack(spacing: CGFloat.ds.spacing.m) {
          VStack(alignment: .leading, spacing: 2) {
            Text("Log baseline tests")
              .dsTextStyle(.bodyMSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Text("Optional. 3 quick tests to compare with later. For now you pick weights by effort.")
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
    TodayReadyView(
      session: .preview, previous: .preview, showsBaselineCard: true, onStart: {}, onBaselineTests: {}
    )
    .padding()
  }
  .background(Color.ds.bg.canvas)
}
