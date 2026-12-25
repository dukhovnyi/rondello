import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `11n Block details`: every exercise of the part with its glyph, dose and a short description.
/// A tap on an exercise opens its guide.
struct WorkoutPartView: View {
  @Bindable var model: WorkoutPartModel

  var body: some View {
    NavigationStack(path: $model.path) {
      list
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: ExerciseGuide.self) { ExerciseGuideView(guide: $0) }
    }
    .tint(Color.ds.text.primary)
    .presentationDragIndicator(.visible)
    .task { await model.task() }
  }

  private var list: some View {
    DSStepScreen(
      eyebrow: "\(model.part.minutes) min",
      title: "\(model.part.name)",
      subtitle: model.part.instructions.map { "\($0)" },
      titleStyle: .display3
    ) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xl) {
        ForEach(Array(model.part.items.enumerated()), id: \.offset) { _, item in
          row(item)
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
  }

  @ViewBuilder private func row(_ item: WorkoutItem) -> some View {
    let info = model.info[item]
    let content = DSGlyphRow(
      "\(item.name)",
      value: item.dose.isEmpty ? nil : "\(item.dose)",
      message: info.map { "\($0.summary)" },
      glyph: (info?.id ?? item.exerciseID?.rawValue).flatMap(MovementGlyph.image),
      showsChevron: info != nil
    )
    if info == nil {
      content
    } else {
      Button { model.itemTapped(item) } label: { content }
        .buttonStyle(.plain)
        .accessibilityHint(Text("Shows how to do it step by step"))
    }
  }
}

#Preview {
  WorkoutPartView(model: WorkoutPartModel(part: .block(WorkoutPlan.preview.blocks[1]), equipment: []))
}
