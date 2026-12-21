import SwiftUI

/// Category mark drawn with shapes: Strength = bar, Metcon = X, Engine = ring.
public struct DSCategoryGlyph: View {
  private let category: DSCategory
  private let size: CGFloat

  public init(_ category: DSCategory, size: CGFloat = 16) {
    self.category = category
    self.size = size
  }

  public var body: some View {
    glyph
      .frame(width: size, height: size)
      .accessibilityElement()
      .accessibilityLabel(Text(category.rawValue.capitalized))
  }

  @ViewBuilder
  private var glyph: some View {
    let thickness = size * 0.28
    switch category {
    case .strength:
      Capsule(style: .circular)
        .fill(Color.ds.category.strength)
        .frame(width: size, height: thickness)
    case .metcon:
      ZStack {
        Capsule(style: .circular).fill(Color.ds.category.metcon).frame(width: size * 1.2, height: thickness).rotationEffect(.degrees(45))
        Capsule(style: .circular).fill(Color.ds.category.metcon).frame(width: size * 1.2, height: thickness).rotationEffect(.degrees(-45))
      }
    case .engine:
      Circle()
        .strokeBorder(Color.ds.category.engine, lineWidth: thickness)
    }
  }
}

#Preview("Category glyphs") {
  HStack(spacing: 24) {
    ForEach(DSCategory.allCases, id: \.self) { DSCategoryGlyph($0, size: 24) }
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
