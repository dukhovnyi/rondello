import SwiftUI

/// Figma Gyms `Active Gym`: tappable ink card for the one item in use, with a status tag,
/// a hint with a chevron and the brand ring cut by its edge.
public struct DSFeaturedCard: View {
  private let tag: LocalizedStringKey
  private let title: LocalizedStringKey
  private let detail: LocalizedStringKey
  private let hint: LocalizedStringKey
  private let action: () -> Void

  public init(
    tag: LocalizedStringKey,
    title: LocalizedStringKey,
    detail: LocalizedStringKey,
    hint: LocalizedStringKey,
    action: @escaping () -> Void
  ) {
    self.tag = tag
    self.title = title
    self.detail = detail
    self.hint = hint
    self.action = action
  }

  public var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.hero, style: .continuous)
    Button(action: action) {
      VStack(alignment: .leading, spacing: 14) {
        VStack(alignment: .leading, spacing: 6) {
          DSTag(tag, kind: .success)
          Text(title)
            .dsTextStyle(.display3)
            .multilineTextAlignment(.leading)
          Text(detail)
            .dsTextStyle(.bodyS)
            .opacity(0.75)
        }
        // Keeps the text off the ring.
        .padding(.trailing, 105)
        HStack(spacing: CGFloat.ds.spacing.xs) {
          Text(hint)
            .dsTextStyle(.bodyS)
            .multilineTextAlignment(.leading)
            .opacity(0.75)
          Image(systemName: "chevron.right")
            .font(.system(size: 11, weight: .bold))
            .frame(width: 16, height: 16)
            .accessibilityHidden(true)
        }
        // The ring curves away at the bottom.
        .padding(.trailing, 70)
      }
      .foregroundStyle(Color.ds.text.inverse)
      .fixedSize(horizontal: false, vertical: true)
      .padding(18)
      .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
      .background(alignment: .topTrailing) {
        Circle()
          .strokeBorder(Color.ds.brand.primary, lineWidth: 30)
          .frame(width: 170, height: 170)
          .offset(x: 45, y: 10)
          .accessibilityHidden(true)
      }
      .background(Color.ds.card.inverseBg)
      .clipShape(shape)
      .contentShape(shape)
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
  }
}

#Preview("Featured card") {
  DSFeaturedCard(
    tag: "Active",
    title: "Box Poblenou",
    detail: "Race-ready · 27 items",
    hint: "Your plan is built for this gym"
  ) {}
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
