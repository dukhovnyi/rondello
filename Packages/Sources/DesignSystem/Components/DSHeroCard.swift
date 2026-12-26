import SwiftUI

/// Figma Today `Hero`: ink card with the brand ring cut by its corner. The button goes below it.
public struct DSHeroCard: View {
  private let eyebrow: LocalizedStringKey
  private let title: LocalizedStringKey
  private let message: LocalizedStringKey
  private let messageSystemImage: String?
  private let mark: Mark?

  /// A small sign after the last word of the title. It says something about the title and is not a button.
  public struct Mark: Sendable {
    let systemImage: String
    let accessibilityLabel: LocalizedStringResource

    public init(systemImage: String, accessibilityLabel: LocalizedStringResource) {
      self.systemImage = systemImage
      self.accessibilityLabel = accessibilityLabel
    }
  }

  public init(
    eyebrow: LocalizedStringKey,
    title: LocalizedStringKey,
    message: LocalizedStringKey,
    messageSystemImage: String? = nil,
    mark: Mark? = nil
  ) {
    self.messageSystemImage = messageSystemImage
    self.mark = mark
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
      markedTitle
        .dsTextStyle(.display3)
        // The mark must not touch the ring: it wraps together with the last word.
        .padding(.trailing, mark == nil ? 75 : 100)
        .accessibilityLabel(titleLabel)
        .accessibilityAddTraits(.isHeader)
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        if let messageSystemImage {
          Image(systemName: messageSystemImage)
            .accessibilityHidden(true)
        }
        Text(message)
      }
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

  /// Part of the text, so it follows the last word when the title wraps.
  private var markedTitle: Text {
    guard let mark else { return Text(title) }
    // No-break spaces keep the mark from starting a line of its own.
    return Text(title) + Text(verbatim: "\u{00A0}\u{00A0}")
      + Text(Image(systemName: mark.systemImage)).font(.system(.title3, weight: .medium))
  }

  private var titleLabel: Text {
    guard let mark else { return Text(title) }
    return Text(title) + Text(verbatim: ". ") + Text(mark.accessibilityLabel)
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
