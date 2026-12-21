import CoreText
import Foundation
import UIKit

/// Registration and lookup of the fonts bundled with the design system.
public enum DSFonts {
  /// PostScript names of the display face (Fraunces, OFL). Must match the files in `Resources/Fonts`.
  public static let displayBold = "Fraunces-Bold"
  public static let displaySemiBold = "Fraunces-SemiBold"

  /// Registers every `.ttf`/`.otf` in the module's `Fonts` folder. Call once at app launch.
  /// Safe to call more than once; already-registered fonts are skipped.
  public static func register() {
    let urls = ["ttf", "otf"].flatMap {
      Bundle.module.urls(forResourcesWithExtension: $0, subdirectory: "Fonts") ?? []
    }
    for url in urls {
      CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
  }

  /// Whether a font with this PostScript name can be used (bundled and registered, or system).
  static func isAvailable(_ postScriptName: String) -> Bool {
    UIFont(name: postScriptName, size: 12) != nil
  }
}
