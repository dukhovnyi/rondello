import DesignSystem
import Models
import PlanClient
import SwiftUI

/// The inside of one part of a workout, without its name: how to do it, exercises with doses, and advice.
struct WorkoutPartDetails: View {
  let part: WorkoutPart
  var showsInstructions = true
  let showsNotes: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      if showsInstructions, let instructions = part.instructions { caption(instructions) }
      items
      if showsNotes {
        ForEach(part.notes, id: \.self) { caption($0) }
      }
    }
    .multilineTextAlignment(.leading)
  }

  private var items: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      ForEach(Array(part.items.enumerated()), id: \.offset) { _, item in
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

#Preview {
  WorkoutPartDetails(part: .block(WorkoutPlan.preview.blocks[1]), showsNotes: true)
    .padding()
}
