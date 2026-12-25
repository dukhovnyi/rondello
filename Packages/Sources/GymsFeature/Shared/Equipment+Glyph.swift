import Models
import SwiftUI

extension Equipment {
  /// Figma page "Equipment": one glyph per item, named after its ID.
  var glyphName: String { "equipment-\(rawValue)" }

  public var glyph: Image { Image(glyphName, bundle: .module) }
}
