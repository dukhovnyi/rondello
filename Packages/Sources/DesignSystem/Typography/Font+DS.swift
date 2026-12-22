import SwiftUI

public extension Font {
  /// Design-system fonts. Prefer `View.dsTextStyle(_:)`, which also applies tracking and case.
  ///
  /// UI text uses SF Pro (Figma uses Inter as a stand-in) through text styles, so it scales with
  /// Dynamic Type at exactly the Figma sizes at the default setting.
  enum ds {
    // MARK: Display (Fraunces)
    /// 44 pt bold.
    public static var display1: Font { display(DSFonts.displayBold, size: 44, weight: .bold, relativeTo: .largeTitle) }
    /// 34 pt bold.
    public static var display2: Font { display(DSFonts.displayBold, size: 34, weight: .bold, relativeTo: .title) }
    /// 26 pt bold. Figma `Display/M`.
    public static var display3: Font { display(DSFonts.displayBold, size: 26, weight: .bold, relativeTo: .title2) }
    /// 20 pt semibold.
    public static var display4: Font { display(DSFonts.displaySemiBold, size: 20, weight: .semibold, relativeTo: .title3) }

    // MARK: Body (SF Pro)
    /// 17 pt regular. Figma `Body/L`.
    public static var bodyL: Font { .body }
    /// 15 pt regular. Figma `Body/M`.
    public static var bodyM: Font { .subheadline }
    /// 15 pt semibold. Figma `Body/M Semibold`.
    public static var bodyMSemibold: Font { .subheadline.weight(.semibold) }
    /// Body/L Semibold: SF Pro 17 semibold.
    public static var bodyLSemibold: Font { .body.weight(.semibold) }
    /// 13 pt regular. Figma `Body/S`.
    public static var bodyS: Font { .footnote }

    // MARK: Labels (uppercase, wide tracking via `dsTextStyle`)
    /// 11 pt semibold. Figma `Label/Caps`.
    public static var labelCaps: Font { .caption2.weight(.semibold) }
    /// 13 pt bold. Figma `Label/Caps L`.
    public static var labelCapsL: Font { .footnote.weight(.bold) }

    // MARK: Metrics
    /// Timers, weights, reps: SF Pro Expanded Heavy with tabular digits. Figma uses Inter Black as a stand-in.
    public static func metric(size: CGFloat) -> Font {
      .system(size: size, weight: .heavy).width(.expanded).monospacedDigit()
    }

    private static func display(_ name: String, size: CGFloat, weight: Font.Weight, relativeTo style: Font.TextStyle) -> Font {
      if DSFonts.isAvailable(name) {
        return .custom(name, size: size, relativeTo: style)
      }
      // Fallback until Fraunces is bundled: system serif (New York) at the same size.
      return .system(size: size, weight: weight, design: .serif)
    }
  }
}
