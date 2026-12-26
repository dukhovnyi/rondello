import DesignSystem
import SnapshotTesting
import SwiftUI
import Testing
@testable import DesignSystemPlaybook

/// Every Playbook page = every component in every state.
/// Recorded on the iPhone 16 simulator, iOS 18.5; run on the same device and OS.
/// Display text uses the serif fallback until Fraunces is bundled; re-record (and review the diff) after adding it.
@MainActor
@Suite(.snapshots(record: .missing))
struct PlaybookSnapshotTests {
  private func page(
    _ page: PlaybookPage,
    scheme: ColorScheme,
    palette: PlaybookPalette = .rondello,
    dynamicType: DynamicTypeSize = .large
  ) -> some View {
    PlaybookPageContent(page: page)
      .padding(CGFloat.ds.spacing.margin)
      .frame(width: 393)
      .fixedSize(horizontal: false, vertical: true)
      .background(Color.ds.bg.canvas)
      .environment(\.dsTheme, palette.theme)
      .environment(\.colorScheme, scheme)
      .dynamicTypeSize(dynamicType)
  }

  @Test(arguments: PlaybookPage.allCases)
  func light(page: PlaybookPage) {
    assertSnapshot(of: self.page(page, scheme: .light), as: .image(layout: .sizeThatFits), named: page.rawValue)
  }

  @Test(arguments: PlaybookPage.allCases)
  func dark(page: PlaybookPage) {
    assertSnapshot(of: self.page(page, scheme: .dark), as: .image(layout: .sizeThatFits), named: page.rawValue)
  }

  @Test(arguments: [PlaybookPage.colors, .button, .chip, .toggleSwitch])
  func oceanPalette(page: PlaybookPage) {
    assertSnapshot(of: self.page(page, scheme: .light, palette: .ocean), as: .image(layout: .sizeThatFits), named: page.rawValue)
  }

  @Test(arguments: [PlaybookPage.button, .textField, .banner, .toggleSwitch])
  func accessibilityDynamicType(page: PlaybookPage) {
    assertSnapshot(
      of: self.page(page, scheme: .light, dynamicType: .accessibility3),
      as: .image(layout: .sizeThatFits),
      named: page.rawValue
    )
  }
}
