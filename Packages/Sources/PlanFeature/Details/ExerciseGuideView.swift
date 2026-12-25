import DesignSystem
import EquipmentUI
import Models
import PlanClient
import SwiftUI

/// Figma `12b Exercise guide`. "Swap exercise" arrives with substitutions.
struct ExerciseGuideView: View {
  let guide: ExerciseGuide

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xl) {
        DSGlyphHero(
          glyph: MovementGlyph.image(guide.info.id),
          caption: guide.pattern.map { "Pattern: \($0)" }
        )
        head
        if !guide.equipment.isEmpty { equipment }
        steps
        if let standard = guide.info.guide.standard {
          section(guide.countsReps ? "Rep standard" : "What counts") { text(standard) }
        }
        if !guide.info.guide.mistakes.isEmpty { mistakes }
        if let easier = guide.info.guide.easier {
          section("Make it easier") { text(easier) }
        }
        DSBanner(message: "Stop if you feel sharp pain. Rondello gives training guidance, not medical advice.")
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.m)
    }
    .background(Color.ds.bg.canvas)
    .navigationTitle(Text(verbatim: guide.partName))
    .navigationBarTitleDisplayMode(.inline)
    .toolbarBackground(Color.ds.bg.canvas, for: .navigationBar)
  }

  private var head: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
      Text("Exercise guide")
        .dsLabelStyle()
        .foregroundStyle(Color.ds.text.secondary)
      Text(verbatim: guide.item.name)
        .dsTextStyle(.display2)
        .foregroundStyle(Color.ds.text.primary)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityAddTraits(.isHeader)
      if !guide.item.dose.isEmpty {
        DSTag("\(guide.item.dose)", kind: .category(.metcon))
      }
    }
  }

  private var equipment: some View {
    section("Equipment") {
      DSFlowLayout {
        ForEach(guide.equipment, id: \.self) { DSGlyphLabel($0.title, glyph: $0.glyph) }
      }
    }
  }

  private var steps: some View {
    section("How to do it", spacing: CGFloat.ds.spacing.m) {
      ForEach(Array(guide.info.guide.steps.enumerated()), id: \.offset) { index, step in
        DSNumberedStep(index + 1, "\(step)")
      }
    }
  }

  private var mistakes: some View {
    section("Common mistakes") {
      ForEach(guide.info.guide.mistakes, id: \.self) { mistake in
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
          Text(verbatim: "•")
            .dsTextStyle(.bodyM)
            .foregroundStyle(Color.ds.text.primary)
            .accessibilityHidden(true)
          text(mistake)
        }
      }
    }
  }

  private func section(
    _ title: LocalizedStringKey,
    spacing: CGFloat = CGFloat.ds.spacing.s,
    @ViewBuilder content: () -> some View
  ) -> some View {
    VStack(alignment: .leading, spacing: spacing) {
      DSSectionLabel(title)
      content()
    }
  }

  private func text(_ text: String) -> some View {
    Text(verbatim: text)
      .dsTextStyle(.bodyM)
      .foregroundStyle(Color.ds.text.primary)
      .fixedSize(horizontal: false, vertical: true)
  }
}
