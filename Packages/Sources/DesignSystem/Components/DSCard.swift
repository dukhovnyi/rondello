import SwiftUI

/// Container surface with the card radius and border.
public struct DSCard<Content: View>: View {
  public enum Style: Sendable {
    /// White (light) surface with a hairline border.
    case surface
    /// Ink surface; put inverse text on it.
    case inverse
  }

  private let style: Style
  private let isSelected: Bool
  private let padding: CGFloat
  private let cornerRadius: CGFloat
  private let content: Content

  public init(
    style: Style = .surface,
    isSelected: Bool = false,
    padding: CGFloat = CGFloat.ds.spacing.l,
    cornerRadius: CGFloat = CGFloat.ds.radius.card,
    @ViewBuilder content: () -> Content
  ) {
    self.style = style
    self.isSelected = isSelected
    self.padding = padding
    self.cornerRadius = cornerRadius
    self.content = content()
  }

  public var body: some View {
    let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    content
      .padding(padding)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(shape.fill(style == .surface ? Color.ds.card.bg : Color.ds.card.inverseBg))
      .overlay {
        if style == .surface {
          shape.strokeBorder(
            isSelected ? Color.ds.card.borderSelected : Color.ds.card.border,
            lineWidth: isSelected ? CGFloat.ds.border.emphasis : CGFloat.ds.border.hairline
          )
        }
      }
  }
}

#Preview("Cards") {
  VStack(spacing: 16) {
    DSCard {
      VStack(alignment: .leading, spacing: 8) {
        DSTag("Strength", kind: .category(.strength))
        Text("Back squat 5×5").dsTextStyle(.bodyMSemibold).foregroundStyle(Color.ds.text.primary)
      }
    }
    DSCard(isSelected: true) {
      Text("Selected").dsTextStyle(.bodyM).foregroundStyle(Color.ds.text.primary)
    }
    DSCard(style: .inverse) {
      Text("Inverse").dsTextStyle(.bodyM).foregroundStyle(Color.ds.text.inverse)
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
