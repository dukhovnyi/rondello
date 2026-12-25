import SwiftUI

/// Figma Today `Hero`: ink card with the brand ring cut by its corner. The button goes below it.
public struct DSHeroCard: View {
  private let eyebrow: LocalizedStringKey
  private let title: LocalizedStringKey
  private let message: LocalizedStringKey

  public init(eyebrow: LocalizedStringKey, title: LocalizedStringKey, message: LocalizedStringKey) {
    self.eyebrow = eyebrow
    self.title = title
    self.message = message
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(eyebrow)
        .dsLabelStyle()
        // Keeps the text off the ring.
        .padding(.trailing, 80)
      Text(title)
        .dsTextStyle(.display3)
        .padding(.trailing, 75)
        .accessibilityAddTraits(.isHeader)
      Text(message)
        .dsTextStyle(.bodyM)
        .opacity(0.8)
    }
    .foregroundStyle(Color.ds.text.inverse)
    .fixedSize(horizontal: false, vertical: true)
    .padding(.horizontal, 20)
    .padding(.vertical, 22)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(alignment: .topTrailing) {
      Circle()
        .strokeBorder(Color.ds.brand.primary, lineWidth: 30)
        .frame(width: 170, height: 170)
        .offset(x: 55, y: -60)
        .accessibilityHidden(true)
    }
    .background(Color.ds.card.inverseBg)
    .clipShape(RoundedRectangle(cornerRadius: CGFloat.ds.radius.hero, style: .continuous))
  }
}

#Preview("Hero card") {
  DSHeroCard(
    eyebrow: "Welcome to Rondello",
    title: "Where do you train?",
    message: "Your plan is built from the equipment you actually have. Adding a gym takes about 2 minutes."
  )
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
