import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11s Two workouts done`: nothing more to start today.
struct TodayTwoDoneView: View {
  /// In the order they were done.
  let sessions: [Workout]
  let review: WorkoutReviewModel?
  var onReviewResized: (CGFloat) -> Void = { _ in }
  let onSession: (Workout) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      DSHeroCard(eyebrow: "Done today", title: title, message: "\(total) in total", messageSystemImage: "clock")
      DSBanner("That's enough for today", message: "Eat, sleep, recover. The next workout is ready tomorrow.")
      DSSectionLabel("What you did")
      if let review { WorkoutReviewView(model: review, title: reviewTitle, onResized: onReviewResized) }
      DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
        VStack(spacing: 0) {
          ForEach(sessions) { session in
            if session.id != sessions.first?.id { ListDivider() }
            if session.plan == nil {
              row(session)
            } else {
              Button { onSession(session) } label: {
                row(session).contentShape(Rectangle())
              }
              .buttonStyle(.plain)
              .accessibilityHint(Text("Shows what was in it and your note"))
            }
          }
        }
      }
    }
  }

  private func row(_ session: Workout) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
      HStack(spacing: CGFloat.ds.spacing.s) {
        Text(verbatim: session.title)
          .dsTextStyle(.bodyLSemibold)
          .foregroundStyle(Color.ds.text.primary)
        Spacer(minLength: 0)
        if session.plan != nil {
          Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.ds.text.tertiary)
            .accessibilityHidden(true)
        }
      }
      HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
        Text(verbatim: detail(of: session))
        Spacer(minLength: 0)
        Text(verbatim: session.durationText ?? "")
      }
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
    }
    .multilineTextAlignment(.leading)
    .padding(CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
  }

  private func detail(of session: Workout) -> String {
    let blocks = session.plan.map { $0.blocks.count == 1 ? String(localized: "1 block") : String(localized: "\($0.blocks.count) blocks") }
    return [session.timeRangeText, blocks].compactMap(\.self).joined(separator: " · ")
  }

  private var title: LocalizedStringKey {
    switch sessions.count(where: { $0.plan != nil }) {
    case 0: "Two walks"
    case 1: "Workout and walk"
    default: "Two workouts"
    }
  }

  private var total: String {
    Duration.seconds(sessions.compactMap(\.duration).reduce(0, +)).minutesText
  }

  /// A walk is not rated, so with one there is only one workout to ask about.
  private var reviewTitle: LocalizedStringKey {
    sessions.allSatisfy { $0.plan != nil } ? "How was the second one?" : "How was the workout?"
  }
}

#Preview {
  ScrollView {
    TodayTwoDoneView(
      sessions: [.preview], review: WorkoutReviewModel(workout: .preview), onSession: { _ in }
    )
    .padding()
  }
  .background(Color.ds.bg.canvas)
}
