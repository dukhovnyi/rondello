import DesignSystem
import SwiftUI
import Testing
@testable import DesignSystemPlaybook

@MainActor
@Suite struct PlaybookModelTests {
  @Test func pageTappedPushesPage() {
    let model = PlaybookModel()
    model.pageTapped(.button)
    model.pageTapped(.colors)
    #expect(model.path == [.button, .colors])
  }

  @Test func settingsButtonPresentsAndDoneDismisses() {
    let model = PlaybookModel()
    model.settingsButtonTapped()
    #expect(model.isSettingsPresented)
    model.settingsDoneButtonTapped()
    #expect(!model.isSettingsPresented)
  }

  @Test func paletteDrivesTheme() {
    let model = PlaybookModel()
    #expect(model.theme == .rondello)
    model.palette = .ocean
    #expect(model.theme == DSTheme(palette: .ocean))
  }

  @Test func resetRestoresDefaultsButKeepsNavigation() {
    let model = PlaybookModel(
      path: [.chip],
      palette: .ocean,
      appearance: .dark,
      dynamicTypeSize: .accessibility3,
      comparesAppearances: true
    )
    #expect(model.hasCustomSettings)
    model.resetSettingsButtonTapped()
    #expect(!model.hasCustomSettings)
    #expect(model.palette == .rondello)
    #expect(model.appearance == .system)
    #expect(model.dynamicTypeSize == .large)
    #expect(!model.comparesAppearances)
    #expect(model.path == [.chip])
  }

  @Test func everyPageBelongsToExactlyOneGroup() {
    let grouped = PlaybookGroup.allCases.flatMap(\.pages)
    #expect(grouped.count == PlaybookPage.allCases.count)
    #expect(Set(grouped) == Set(PlaybookPage.allCases))
    #expect(PlaybookGroup.allCases.allSatisfy { !$0.pages.isEmpty })
  }
}
