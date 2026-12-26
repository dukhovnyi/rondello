import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11h.1`–`11h.3 Workout in progress` and `11m.1 Recovery walk`: the running time and
/// every part in the order of the plan, with the current one open. Finish is pinned below, in `TodayFinishBar`.
struct TodayActiveView: View {
  let workout: Workout
  var isSecondToday = false
  let progressSaveFailed: Bool
  let onPart: (WorkoutPart) -> Void
  let onToggleDone: (Int) -> Void
  let onSkip: (Int) -> Void
  let onResumeSkipped: (Int) -> Void
  let onRetrySave: () -> Void

  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      switch workout.activity {
      case let .training(plan):
        training(plan)
      case let .recoveryWalk(minutes):
        DSWorkoutHero(title: "Recovery walk", timer: timer, message: "About \(minutes) min, easy pace")
        DSBanner(message: "Stop and rest if you feel worse. If it doesn't pass, talk to a doctor.")
      }
    }
  }

  private var timer: Text { Text(workout.startedAt, style: .timer) }

  @ViewBuilder private func training(_ plan: WorkoutPlan) -> some View {
    let parts = plan.parts
    let current = workout.progress.currentPart(of: parts.count)
    DSWorkoutHero(
      title: "\(plan.title)",
      timer: timer,
      message: "\(summary(of: plan))",
      parts: parts.indices.map { workout.progress[$0] == .done }
    )
    if progressSaveFailed {
      DSBanner("Your last tap isn't saved yet", message: "Keep the app open and try again.", kind: .warning)
      DSButton("Try again", variant: .outline, size: .small, trailingSystemImage: "arrow.clockwise", action: onRetrySave)
    }
    list(parts, current: current)
    if current == nil {
      lastBlockMessage(hasSkipped: parts.indices.contains { workout.progress[$0] == .skipped })
    }
  }

  private func lastBlockMessage(hasSkipped: Bool) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
      Text("That was the last block")
        .dsTextStyle(.display4)
        .foregroundStyle(Color.ds.text.primary)
        .accessibilityAddTraits(.isHeader)
      Text(
        hasSkipped
          ? "Finish to save your time, or tap a skipped block to do it now."
          : "Finish to save your time."
      )
      .dsTextStyle(.bodyM)
      .foregroundStyle(Color.ds.text.secondary)
    }
    .padding(.vertical, CGFloat.ds.spacing.xs)
  }

  /// Every part in the order of the plan. Rows never move: the current one opens in place.
  private func list(_ parts: [WorkoutPart], current: Int?) -> some View {
    DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
      VStack(spacing: 0) {
        ForEach(parts.indices, id: \.self) { index in
          if index != parts.indices.first {
            ListDivider()
          }
          row(parts[index], index: index, isCurrent: index == current)
          if index == current {
            CurrentPartDetails(
              part: parts[index],
              onDetails: { onPart(parts[index]) },
              onDone: { onToggleDone(index) },
              onSkip: { onSkip(index) }
            )
            .transition(.opacity)
          }
        }
      }
    }
    .animation(reduceMotion ? nil : .snappy, value: current)
  }

  private func row(_ part: WorkoutPart, index: Int, isCurrent: Bool) -> some View {
    let mark = workout.progress[index]
    let status: DSSessionRow.Status =
      switch mark {
      case .done: .done
      case .skipped: .skipped
      case nil: isCurrent ? .current : .next
      }
    return DSSessionRow(
      "\(part.name)",
      value: "\(part.minutes) min",
      status: status,
      hint: mark == .skipped ? "Makes it the current block" : "Shows how to do each exercise",
      onToggle: { onToggleDone(index) },
      onTap: { if mark == .skipped { onResumeSkipped(index) } else { onPart(part) } }
    )
  }

  private func summary(of plan: WorkoutPlan) -> String {
    if isSecondToday { return String(localized: "\(plan.minutes) min · second today") }
    if plan.mode == .light { return String(localized: "\(plan.minutes) min · short and easy for today") }
    if workout.checkIn.feeling == .okay { return String(localized: "\(plan.minutes) min · eased for today") }
    if plan.mode == .returning { return String(localized: "\(plan.minutes) min · easing back in") }
    return String(localized: "\(plan.minutes) min planned")
  }
}

#Preview {
  ScrollView {
    TodayActiveView(
      workout: .preview, progressSaveFailed: false, onPart: { _ in }, onToggleDone: { _ in }, onSkip: { _ in },
      onResumeSkipped: { _ in }, onRetrySave: {}
    )
    .padding()
  }
  .background(Color.ds.bg.canvas)
}
