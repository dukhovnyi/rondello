import SwiftUI

/// Neutral ramp (Figma `neutral/0 … neutral/900`).
///
/// `s700` and `s850` are not in Figma yet; they exist only for the code-side dark mode proposal.
public struct DSNeutralRamp: Sendable, Equatable {
  public var s0: Color
  public var s25: Color
  public var s50: Color
  public var s100: Color
  public var s200: Color
  public var s400: Color
  public var s600: Color
  public var s700: Color
  public var s800: Color
  public var s850: Color
  public var s900: Color

  public init(
    s0: Color, s25: Color, s50: Color, s100: Color, s200: Color, s400: Color,
    s600: Color, s700: Color, s800: Color, s850: Color, s900: Color
  ) {
    self.s0 = s0; self.s25 = s25; self.s50 = s50; self.s100 = s100; self.s200 = s200
    self.s400 = s400; self.s600 = s600; self.s700 = s700; self.s800 = s800; self.s850 = s850
    self.s900 = s900
  }
}
