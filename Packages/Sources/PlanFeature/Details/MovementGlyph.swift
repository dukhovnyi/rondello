import SwiftUI
import UIKit

/// Figma page "Equipment", frame "Movement glyphs": one glyph per exercise and drill, named after its ID.
enum MovementGlyph {
  static func name(_ id: String) -> String { "exercise-\(id)" }

  /// `nil` for a movement this version has no glyph for, for example one removed from the library.
  static func image(_ id: String) -> Image? {
    UIImage(named: name(id), in: PlanFeatureResources.bundle, with: nil).map(Image.init(uiImage:))
  }
}
