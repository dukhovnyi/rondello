import DesignSystem
import Models
import PlanClient
import SwiftUI

/// The whole workout: warm-up, blocks and cool-down, in order.
/// With `onPart`, a tap on a card shows how to do its exercises; without it, this is only a record of what was in it.
struct WorkoutPlanView: View {
  let plan: WorkoutPlan
  var onPart: ((WorkoutPart) -> Void)?

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      ForEach(Array(plan.parts.enumerated()), id: \.offset) { _, part in
        card(part)
      }
    }
  }

  @ViewBuilder private func card(_ part: WorkoutPart) -> some View {
    if let onPart {
      Button {
        onPart(part)
      } label: {
        content(part)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .combine)
      .accessibilityHint(Text("Shows how to do each exercise"))
    } else {
      content(part)
        .accessibilityElement(children: .combine)
    }
  }

  private func content(_ part: WorkoutPart) -> some View {
    DSCard(cornerRadius: CGFloat.ds.radius.panel) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
        if let category = part.category {
          DSTag("\(category.title)", kind: .category(category.designCategory))
        }
        // Advice for doing the workout; a record does not need it.
        WorkoutPartSummary(part: part, showsNotes: onPart != nil, showsChevron: onPart != nil)
      }
    }
  }
}

#Preview {
  ScrollView { WorkoutPlanView(plan: .preview, onPart: { _ in }).padding() }
    .background(Color.ds.bg.canvas)
}
