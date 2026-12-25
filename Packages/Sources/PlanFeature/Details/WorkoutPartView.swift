import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11n Block details`: every exercise of the part with its glyph, dose and a short description.
struct WorkoutPartView: View {
  let model: WorkoutPartModel

  var body: some View {
    DSStepScreen(
      eyebrow: "\(model.part.minutes) min",
      title: "\(model.part.name)",
      subtitle: model.part.instructions.map { "\($0)" },
      titleStyle: .display3
    ) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xl) {
        ForEach(Array(model.part.items.enumerated()), id: \.offset) { _, item in
          let info = model.info[item]
          DSGlyphRow(
            "\(item.name)",
            value: item.dose.isEmpty ? nil : "\(item.dose)",
            message: info.map { "\($0.summary)" },
            glyph: (info?.id ?? item.exerciseID?.rawValue).flatMap(MovementGlyph.image)
          )
        }
      }
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
        ForEach(model.part.notes, id: \.self) { note in
          Text(verbatim: note)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    } footer: {
      DSButton("Done", trailingSystemImage: nil) { model.doneButtonTapped() }
    }
    .presentationDragIndicator(.visible)
    .task { await model.task() }
  }
}

#Preview {
  WorkoutPartView(model: WorkoutPartModel(part: .block(WorkoutPlan.preview.blocks[1])))
}
