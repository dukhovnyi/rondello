import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `12 Week plan` card: the day, its state, what the session is about.
struct PlanEntryCard: View {
  let entry: PlanEntry
  let isToday: Bool
  let isSelected: Bool

  var body: some View {
    DSCard(isSelected: isSelected, padding: 14) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
        HStack(spacing: CGFloat.ds.spacing.s) {
          Text(entry.day, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
            .dsLabelStyle()
            .foregroundStyle(Color.ds.text.secondary)
          Spacer(minLength: 0)
          status
          if entry.canBeOpened {
            Image(systemName: "chevron.right")
              .font(.system(size: 13, weight: .semibold))
              .foregroundStyle(Color.ds.text.tertiary)
              .accessibilityHidden(true)
          }
        }
        .frame(minHeight: 22)
        Text(verbatim: title)
          .dsTextStyle(.bodyLSemibold)
          .foregroundStyle(isDone ? Color.ds.text.secondary : Color.ds.text.primary)
        if let detail {
          Text(verbatim: detail)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      .multilineTextAlignment(.leading)
    }
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  @ViewBuilder private var status: some View {
    switch entry.content {
    case .started(_, isActive: true):
      DSTag("In progress", kind: .category(.engine))
    case .started:
      Label("Done", systemImage: "checkmark.circle")
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.state.success)
    case .planned, .restAdvised:
      if isToday {
        DSTag("Today", kind: .category(.engine))
      } else {
        Text("Planned")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
      }
    }
  }

  private var isDone: Bool {
    if case .started(_, isActive: false) = entry.content { true } else { false }
  }

  private var title: String {
    switch entry.content {
    case let .started(workout, _): workout.plan?.title ?? String(localized: "Recovery walk")
    case let .planned(session): session?.title ?? String(localized: "Workout")
    case .restAdvised: String(localized: "Rest or a walk")
    }
  }

  private var detail: String? {
    switch entry.content {
    case let .started(workout, _):
      workout.plan.map { $0.blocks.map(\.name).joined(separator: " · ") }
    case let .planned(session?):
      (session.blocks.map(\.name) + [String(localized: "\(session.minutes) min")]).joined(separator: " · ")
    case .planned(nil):
      String(localized: "Add a gym to see what it will be")
    case .restAdvised:
      String(localized: "Enough training for this week of your return")
    }
  }
}

#Preview {
  VStack {
    PlanEntryCard(
      entry: .started(.preview, isActive: false, day: Workout.preview.startedAt), isToday: false, isSelected: false
    )
    PlanEntryCard(entry: .planned(.planned(.preview), day: Workout.preview.startedAt), isToday: true, isSelected: true)
    PlanEntryCard(entry: .planned(.restAdvised, day: Workout.preview.startedAt), isToday: false, isSelected: false)
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
