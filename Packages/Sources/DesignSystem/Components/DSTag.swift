import SwiftUI

/// Figma `Tag`: small uppercase label for categories and statuses.
public struct DSTag: View {
  public enum Kind: Hashable, Sendable {
    case category(DSCategory)
    case neutral
    case success

    public static let allCases: [Kind] =
      DSCategory.allCases.map { .category($0) } + [.neutral, .success]
  }

  private let title: LocalizedStringKey
  private let kind: Kind

  public init(_ title: LocalizedStringKey, kind: Kind) {
    self.title = title
    self.kind = kind
  }

  public var body: some View {
    Text(title)
      .dsLabelStyle()
      .lineLimit(1)
      .foregroundStyle(colors.fg)
      .padding(.vertical, CGFloat.ds.spacing.xs)
      .padding(.horizontal, CGFloat.ds.spacing.s)
      .background(
        RoundedRectangle(cornerRadius: CGFloat.ds.radius.tag, style: .continuous).fill(colors.bg)
      )
  }

  private var colors: (fg: DSColorToken, bg: DSColorToken) {
    switch kind {
    case .category(.strength): (Color.ds.tag.strength.fg, Color.ds.tag.strength.bg)
    case .category(.metcon): (Color.ds.tag.metcon.fg, Color.ds.tag.metcon.bg)
    case .category(.engine): (Color.ds.tag.engine.fg, Color.ds.tag.engine.bg)
    case .neutral: (Color.ds.tag.neutral.fg, Color.ds.tag.neutral.bg)
    case .success: (Color.ds.tag.success.fg, Color.ds.tag.success.bg)
    }
  }
}

#Preview("Tags") {
  HStack {
    DSTag("Strength", kind: .category(.strength))
    DSTag("Metcon", kind: .category(.metcon))
    DSTag("Engine", kind: .category(.engine))
    DSTag("Rest", kind: .neutral)
    DSTag("Done", kind: .success)
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
