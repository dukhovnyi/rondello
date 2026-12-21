import DesignSystem
import SwiftUI

struct CategoryGlyphPage: View {
  private let sizes: [CGFloat] = [12, 16, 24, 40]

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Sizes", note: "Strength = bar, Metcon = X, Engine = ring.") {
        ForEach(DSCategory.allCases, id: \.self) { category in
          PlaybookState(category.rawValue) {
            HStack(alignment: .center, spacing: CGFloat.ds.spacing.xl) {
              ForEach(sizes, id: \.self) { DSCategoryGlyph(category, size: $0) }
            }
          }
        }
      }
      PlaybookSection("With tags") {
        ForEach(DSCategory.allCases, id: \.self) { category in
          HStack(spacing: CGFloat.ds.spacing.m) {
            DSCategoryGlyph(category, size: 16)
            DSTag(LocalizedStringKey(category.rawValue.capitalized), kind: .category(category))
          }
        }
      }
      PlaybookSection("On surfaces") {
        HStack(spacing: CGFloat.ds.spacing.m) {
          ForEach(DSCategory.allCases, id: \.self) { category in
            DSCard { DSCategoryGlyph(category, size: 24).frame(maxWidth: .infinity) }
          }
        }
      }
    }
  }
}

#Preview {
  ScrollView { CategoryGlyphPage().padding() }.background(Color.ds.bg.canvas)
}
