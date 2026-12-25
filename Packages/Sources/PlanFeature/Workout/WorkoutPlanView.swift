import DesignSystem
import Models
import PlanClient
import SwiftUI

/// The whole workout: warm-up, blocks and cool-down, in order. A tap on a card shows how to do its exercises.
struct WorkoutPlanView: View {
  let plan: WorkoutPlan
  let onPart: (WorkoutPart) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      card(.warmUp(plan.warmUp))
      ForEach(Array(plan.blocks.enumerated()), id: \.offset) { _, block in
        card(.block(block))
      }
      card(.coolDown(plan.coolDown))
    }
  }

  private func card(_ part: WorkoutPart) -> some View {
    Button {
      onPart(part)
    } label: {
      DSCard(cornerRadius: CGFloat.ds.radius.panel) {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          if case let .block(block) = part {
            DSTag("\(block.category.title)", kind: .category(block.category.designCategory))
          }
          heading(part)
          if let instructions = part.instructions { caption(instructions) }
          items(part.items)
          ForEach(part.notes, id: \.self) { caption($0) }
        }
        .multilineTextAlignment(.leading)
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityHint(Text("Shows how to do each exercise"))
  }

  private func heading(_ part: WorkoutPart) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
      Text(verbatim: part.name)
        .dsTextStyle(.bodyLSemibold)
        .foregroundStyle(Color.ds.text.primary)
      Spacer(minLength: 0)
      Text("\(part.minutes) min")
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.secondary)
      Image(systemName: "chevron.right")
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(Color.ds.text.tertiary)
        .accessibilityHidden(true)
    }
  }

  private func items(_ items: [WorkoutItem]) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      ForEach(Array(items.enumerated()), id: \.offset) { _, item in
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.m) {
          Text(verbatim: item.name)
            .foregroundStyle(Color.ds.text.primary)
          Spacer(minLength: 0)
          Text(verbatim: item.dose)
            .foregroundStyle(Color.ds.text.secondary)
            .fixedSize()
        }
        .dsTextStyle(.bodyM)
      }
    }
  }

  private func caption(_ text: String) -> some View {
    Text(verbatim: text)
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
      .fixedSize(horizontal: false, vertical: true)
  }
}

private extension TrainingCategory {
  var designCategory: DSCategory {
    switch self {
    case .strength: .strength
    case .metcon: .metcon
    case .engine: .engine
    }
  }
}

#Preview {
  ScrollView { WorkoutPlanView(plan: .preview, onPart: { _ in }).padding() }
    .background(Color.ds.bg.canvas)
}
