import DesignSystem
import SwiftUI

struct ColorsPage: View {
  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Semantic", note: "Roles. Features use these and component tokens only.") {
        ColorsPageTokens(semantic: true)
      }
      PlaybookSection("Component", note: "Per-component aliases of semantic roles.") {
        ColorsPageTokens(semantic: false)
      }
      PlaybookSection("Palette (primitives)", note: "Raw ramps of the active palette. Never used by features.") {
        ColorsPagePalette()
      }
    }
  }
}

private struct ColorsPageTokens: View {
  let semantic: Bool
  @Environment(\.dsColors) private var colors

  var body: some View {
    let groups = PlaybookColorCatalog.grouped(PlaybookColorCatalog.entries(of: colors))
      .filter { PlaybookColorCatalog.semanticGroups.contains($0.group) == semantic }
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      ForEach(groups, id: \.group) { group in
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          Text(verbatim: group.group).dsLabelStyle().foregroundStyle(Color.ds.text.secondary)
          ForEach(group.entries) { PlaybookSwatch(entry: $0) }
        }
      }
    }
  }
}

private struct ColorsPagePalette: View {
  @Environment(\.dsTheme) private var theme

  var body: some View {
    let groups = PlaybookColorCatalog.grouped(PlaybookColorCatalog.entries(of: theme.palette))
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.l) {
      ForEach(groups, id: \.group) { group in
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          Text(verbatim: group.group).dsLabelStyle().foregroundStyle(Color.ds.text.secondary)
          HStack(spacing: 2) {
            ForEach(group.entries) { entry in
              Rectangle().fill(entry.color).frame(height: 32)
            }
          }
          .clipShape(RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous))
          .accessibilityElement()
          .accessibilityLabel(Text(verbatim: "\(group.group) ramp, \(group.entries.count) stops"))
        }
      }
    }
  }
}

#Preview {
  ScrollView { ColorsPage().padding() }.background(Color.ds.bg.canvas)
}
