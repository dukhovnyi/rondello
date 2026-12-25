import SwiftUI
import UIKit

/// Figma page "Equipment", frame "Movement glyphs": one glyph per exercise and drill, named after its ID.
enum MovementGlyph {
  static func name(_ id: String) -> String { "exercise-\(id)" }

  /// `nil` for a movement this version has no glyph for, for example one removed from the library.
  static func image(_ id: String) -> Image? {
    let bundle = PlanFeatureResources.bundle
    // By name, not from the `UIImage`: only then the vector stays sharp at any size.
    return UIImage(named: name(id), in: bundle, with: nil) == nil ? nil : Image(name(id), bundle: bundle)
  }
}
