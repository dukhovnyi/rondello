import SwiftUI

/// Figma `Banner`: icon, title and message on a tinted background.
/// Onboarding uses the message-only form: icon and one `Body/S` text.
public struct DSBanner: View {
  public enum Kind: String, CaseIterable, Sendable {
    case info, success, warning, promo
  }

  private let kind: Kind
  private let title: LocalizedStringKey?
  private let message: LocalizedStringKey?
  private let systemImage: String

  public init(
    _ title: LocalizedStringKey,
    message: LocalizedStringKey? = nil,
    kind: Kind = .info,
    systemImage: String = "info.circle"
  ) {
    self.kind = kind
    self.title = title
    self.message = message
    self.systemImage = systemImage
  }

  /// Message-only banner: icon and one line of body text, no title.
  public init(
    message: LocalizedStringKey,
    kind: Kind = .info,
    systemImage: String = "info.circle"
  ) {
    self.kind = kind
    self.title = nil
    self.message = message
    self.systemImage = systemImage
  }

  public var body: some View {
    HStack(alignment: .top, spacing: title == nil ? 10 : CGFloat.ds.spacing.m) {
      Image(systemName: systemImage)
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(iconColor)
        .frame(width: 20, height: 20)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 2) {
        if let title {
          Text(title)
            .dsTextStyle(.bodyMSemibold)
        }
        if let message {
          Text(message)
            .dsTextStyle(.bodyS)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .foregroundStyle(foreground)
    .padding(.vertical, CGFloat.ds.spacing.m)
    .padding(.horizontal, 14)
    .background(
      RoundedRectangle(cornerRadius: CGFloat.ds.radius.banner, style: .continuous).fill(background)
    )
    .accessibilityElement(children: .combine)
  }

  private var background: DSColorToken {
    switch kind {
    case .info: Color.ds.banner.info.bg
    case .success: Color.ds.banner.success.bg
    case .warning: Color.ds.banner.warning.bg
    case .promo: Color.ds.banner.promo.bg
    }
  }

  private var foreground: DSColorToken {
    kind == .promo ? Color.ds.banner.promoFg : Color.ds.banner.fg
  }

  private var iconColor: DSColorToken {
    kind == .success ? Color.ds.banner.success.icon : foreground
  }
}

#Preview("Banners") {
  VStack(spacing: 20) {
    ForEach(DSBanner.Kind.allCases, id: \.self) { kind in
      DSBanner(
        "Return mode is on",
        message: "Loads start ~30% below your tests and grow by at most 5% a week.",
        kind: kind
      )
    }
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
