import DesignSystem
import Models
import PlanClient
import SwiftUI

/// The whole workout as one list: warm-up, blocks and cool-down, in order.
/// With `onPart`, a tap on a row shows how to do its exercises; without it, this is only a record of what was in it.
struct WorkoutPlanView: View {
  let plan: WorkoutPlan
  var onPart: ((WorkoutPart) -> Void)?

  var body: some View {
    DSCard(padding: 0, cornerRadius: CGFloat.ds.radius.panel) {
      VStack(spacing: 0) {
        ForEach(Array(plan.parts.enumerated()), id: \.offset) { index, part in
          if index > 0 { ListDivider() }
          row(part)
        }
      }
    }
  }

  @ViewBuilder private func row(_ part: WorkoutPart) -> some View {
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
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      if let category = part.category {
        DSTag("\(category.title)", kind: .category(category.designCategory))
      }
      // Advice for doing the workout; a record does not need it.
      WorkoutPartSummary(part: part, showsNotes: onPart != nil, showsChevron: onPart != nil)
    }
    .padding(CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

#Preview {
  ScrollView { WorkoutPlanView(plan: .preview, onPart: { _ in }).padding() }
    .background(Color.ds.bg.canvas)
}
