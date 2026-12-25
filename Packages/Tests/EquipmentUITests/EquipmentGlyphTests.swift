@testable import EquipmentUI
import Models
import Testing
import UIKit

@MainActor
struct EquipmentGlyphTests {
  @Test(arguments: Equipment.allCases)
  func everyItemHasAGlyph(item: Equipment) {
    #expect(UIImage(named: item.glyphName, in: EquipmentUIResources.bundle, with: nil) != nil)
  }
}
