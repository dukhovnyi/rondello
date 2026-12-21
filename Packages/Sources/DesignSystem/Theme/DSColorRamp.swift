import SwiftUI

/// A 10-stop tonal ramp (Figma `Primitives` collection, e.g. `red/50 … red/900`).
///
/// Primitives are only read by the semantic mapping. Features never use them.
public struct DSColorRamp: Sendable, Equatable {
  public var s50: Color
  public var s100: Color
  public var s200: Color
  public var s300: Color
  public var s400: Color
  public var s500: Color
  public var s600: Color
  public var s700: Color
  public var s800: Color
  public var s900: Color

  public init(
    s50: Color, s100: Color, s200: Color, s300: Color, s400: Color,
    s500: Color, s600: Color, s700: Color, s800: Color, s900: Color
  ) {
    self.s50 = s50; self.s100 = s100; self.s200 = s200; self.s300 = s300; self.s400 = s400
    self.s500 = s500; self.s600 = s600; self.s700 = s700; self.s800 = s800; self.s900 = s900
  }

  /// Convenience for defining a ramp from `0xRRGGBB` values, lightest first.
  public init(hex: [UInt32]) {
    precondition(hex.count == 10, "A DSColorRamp needs exactly 10 stops (50…900).")
    let c = hex.map { Color(hex: $0) }
    self.init(
      s50: c[0], s100: c[1], s200: c[2], s300: c[3], s400: c[4],
      s500: c[5], s600: c[6], s700: c[7], s800: c[8], s900: c[9]
    )
  }
}
