import CoreGraphics

public extension CGFloat {
  /// Design-system spacing, radii and sizes.
  enum ds {
    public enum spacing {
      public static let xs: CGFloat = 4
      public static let s: CGFloat = 8
      public static let m: CGFloat = 12
      public static let l: CGFloat = 16
      public static let xl: CGFloat = 24
      public static let xxl: CGFloat = 32
      /// Horizontal screen margin.
      public static let margin: CGFloat = 24
      /// Gap between sections of a step screen (Figma onboarding frames' auto layout).
      public static let step: CGFloat = 14
    }

    public enum radius {
      public static let tag: CGFloat = 3
      public static let button: CGFloat = 4
      public static let control: CGFloat = 4
      public static let card: CGFloat = 6
      /// Grouped content on Today (Figma `Setup steps`, `Baseline card`).
      public static let panel: CGFloat = 16
      /// Sunken square behind an icon in `DSIconRow`.
      public static let iconTile: CGFloat = 10
      /// Sunken square behind a glyph in `DSGlyphItem`.
      public static let glyphTile: CGFloat = 12
      /// `DSHeroCard`, `DSFeaturedCard`.
      public static let hero: CGFloat = 20
      public static let field: CGFloat = 6
      public static let banner: CGFloat = 6
    }

    public enum size {
      /// Minimum tappable area (Apple HIG).
      public static let hitTarget: CGFloat = 44
      public static let buttonLarge: CGFloat = 56
      public static let buttonSmall: CGFloat = 40
      public static let field: CGFloat = 56
      public static let iconButton: CGFloat = 44
      public static let avatar: CGFloat = 56
    }

    public enum border {
      public static let hairline: CGFloat = 1
      public static let emphasis: CGFloat = 1.5
      public static let focus: CGFloat = 2
    }
  }
}
