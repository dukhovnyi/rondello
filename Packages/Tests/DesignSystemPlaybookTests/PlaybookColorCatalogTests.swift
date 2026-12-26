import DesignSystem
import SwiftUI
import Testing
@testable import DesignSystemPlaybook

@Suite struct PlaybookColorCatalogTests {
  @Test func findsEveryColorTokenWithItsPath() {
    let colors = DSTheme.rondello.light
    let entries = PlaybookColorCatalog.entries(of: colors)
    let paths = entries.map(\.path)
    #expect(paths.contains("bg/canvas"))
    #expect(paths.contains("button/primary/bg"))
    #expect(paths.contains("chip/default/border"))
    #expect(Set(paths).count == paths.count, "paths are unique")
    #expect(entries.first { $0.path == "button/primary/bg" }?.color == colors.button.primary.bg)
  }

  @Test func groupsKeepDeclarationOrderAndSplitSemanticFromComponent() {
    let groups = PlaybookColorCatalog.grouped(PlaybookColorCatalog.entries(of: DSTheme.rondello.light))
    #expect(groups.first?.group == "bg")
    let semantic = groups.filter { PlaybookColorCatalog.semanticGroups.contains($0.group) }.map(\.group)
    #expect(semantic == ["bg", "text", "border", "brand", "category", "state", "tint", "overlay"])
    #expect(groups.contains { $0.group == "button" })
  }

  @Test func paletteHasAllRampStops() {
    let groups = PlaybookColorCatalog.grouped(PlaybookColorCatalog.entries(of: DSPalette.rondello))
    let counts = Dictionary(uniqueKeysWithValues: groups.map { ($0.group, $0.entries.count) })
    #expect(counts["primary"] == 10)
    #expect(counts["secondary"] == 10)
    #expect(counts["success"] == 10)
    #expect(counts["neutral"] == 11)
    #expect(counts["scrim"] == 1)
  }
}
