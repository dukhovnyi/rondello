import SwiftUI

/// The primitive layer: raw ramps grouped by role.
///
/// Swap a palette to restyle the whole app. Figma names the ramps by hue (`red`, `yellow`, `green`);
/// code names them by role so that a re-branded palette still reads correctly:
///
/// | Code        | Figma        |
/// |-------------|--------------|
/// | `primary`   | `red/*`      |
/// | `secondary` | `yellow/*`   |
/// | `success`   | `green/*`    |
/// | `neutral`   | `neutral/*`  |
/// | `scrim`     | `alpha/black-45` base color |
public struct DSPalette: Sendable, Equatable {
  public var primary: DSColorRamp
  public var secondary: DSColorRamp
  public var success: DSColorRamp
  public var neutral: DSNeutralRamp
  /// Base color of overlays; opacity is applied by the semantic mapping.
  public var scrim: Color

  public init(
    primary: DSColorRamp,
    secondary: DSColorRamp,
    success: DSColorRamp,
    neutral: DSNeutralRamp,
    scrim: Color
  ) {
    self.primary = primary
    self.secondary = secondary
    self.success = success
    self.neutral = neutral
    self.scrim = scrim
  }
}

public extension DSPalette {
  /// Rondello brand palette, values from the Figma `Primitives` collection.
  ///
  /// Stops marked `// code-only` are missing in Figma and were added to complete the ramp
  /// for dark mode. Add them to Figma or replace them when the Dark mode is designed.
  static let rondello = DSPalette(
    primary: DSColorRamp(hex: [
      0xFCEAE9, 0xF8CCCA, 0xF09A96, 0xE86A64, 0xE0443D,
      0xD7261E, 0xB81E17, 0x951812, 0x73130E, 0x4D0D09,
    ]),
    secondary: DSColorRamp(hex: [
      0xFFF8E6, 0xFFEDC2, 0xFFE08F, 0xFFD35C, 0xFFC533,
      0xF2B01A, 0xCC8F0A, 0x996A05,
      0x664703, // code-only
      0x3D2A02, // code-only
    ]),
    success: DSColorRamp(hex: [
      0xE6F6EE, 0xC2EAD5,
      0x8FD7B2, // code-only
      0x5CC48F,
      0x39B57C, // code-only
      0x16A66A, 0x0E8A56, 0x0A6B43,
      0x074A2E, // code-only
      0x04301E, // code-only
    ]),
    neutral: DSNeutralRamp(
      s0: Color(hex: 0xFFFFFF),
      s25: Color(hex: 0xF3F3F1),
      s50: Color(hex: 0xEDEDEA),
      s100: Color(hex: 0xE8E8E4),
      s200: Color(hex: 0xDEDED9),
      s400: Color(hex: 0xA3A39F),
      s600: Color(hex: 0x6B6B67),
      s700: Color(hex: 0x3A3A37), // code-only
      s800: Color(hex: 0x2A2A28),
      s850: Color(hex: 0x1F1F1E), // code-only
      s900: Color(hex: 0x141414)
    ),
    scrim: Color(hex: 0x141414)
  )

  /// Example alternative palette (blue primary, teal secondary) to show a one-line palette swap.
  /// Not a brand decision.
  static let ocean = DSPalette(
    primary: DSColorRamp(hex: [
      0xE8F0FE, 0xC6D8FC, 0x93B5F8, 0x5F90F3, 0x3A73EE,
      0x1F5AE0, 0x1848B8, 0x133890, 0x0E2A6B, 0x091B45,
    ]),
    secondary: DSColorRamp(hex: [
      0xE6FAF7, 0xC0F2EA, 0x8AE6D8, 0x55D9C5, 0x2CCDB5,
      0x14B39C, 0x0E917F, 0x0A6F61, 0x074D43, 0x042E28,
    ]),
    success: DSPalette.rondello.success,
    neutral: DSPalette.rondello.neutral,
    scrim: Color(hex: 0x141414)
  )
}
