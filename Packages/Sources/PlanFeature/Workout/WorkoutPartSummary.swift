import DesignSystem
import Models
import PlanClient
import SwiftUI

/// What is in one part of a workout: name, minutes, how to do it, exercises and doses.
struct WorkoutPartSummary: View {
  let part: WorkoutPart
  let showsNotes: Bool
  let showsChevron: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      heading
      WorkoutPartDetails(part: part, showsNotes: showsNotes)
    }
    .multilineTextAlignment(.leading)
  }

  private var heading: some View {
    HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
      Text(verbatim: part.name)
        .dsTextStyle(.bodyLSemibold)
        .foregroundStyle(Color.ds.text.primary)
      Spacer(minLength: 0)
      Text("\(part.minutes) min")
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.secondary)
      if showsChevron {
        Image(systemName: "chevron.right")
          .font(.system(size: 13, weight: .semibold))
          .foregroundStyle(Color.ds.text.tertiary)
          .accessibilityHidden(true)
      }
    }
  }
}

#Preview {
  WorkoutPartSummary(part: .block(WorkoutPlan.preview.blocks[1]), showsNotes: true, showsChevron: true)
    .padding()
}
