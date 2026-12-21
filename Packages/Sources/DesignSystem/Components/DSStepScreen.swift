import DesignSystem
import SwiftUI

/// Figma step screens (onboarding, new gym): display title, optional subtitle, scrolling content
/// and a CTA area pinned above the keyboard / home indicator. Progress headers are added by the caller.
public struct DSStepScreen<Content: View, Footer: View>: View {
  private let title: LocalizedStringKey
  private let subtitle: LocalizedStringKey?
  private let content: Content
  private let footer: Footer

  public init(
    title: LocalizedStringKey,
    subtitle: LocalizedStringKey? = nil,
    @ViewBuilder content: () -> Content,
    @ViewBuilder footer: () -> Footer
  ) {
    self.title = title
    self.subtitle = subtitle
    self.content = content()
    self.footer = footer()
  }

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xl) {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
          Text(title)
            .dsTextStyle(.display2)
            .foregroundStyle(Color.ds.text.primary)
            .accessibilityAddTraits(.isHeader)
          if let subtitle {
            Text(subtitle)
              .dsTextStyle(.bodyM)
              .foregroundStyle(Color.ds.text.secondary)
          }
        }
        content
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.xl)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .scrollDismissesKeyboard(.interactively)
    .safeAreaInset(edge: .bottom) {
      VStack(spacing: CGFloat.ds.spacing.m) {
        footer
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.vertical, CGFloat.ds.spacing.l)
      .background(Color.ds.bg.canvas)
    }
    .background(Color.ds.bg.canvas)
  }
}

#Preview("Step screen") {
  DSStepScreen(title: "What are you training for?", subtitle: "This shapes your weekly mix.") {
    DSCard { Text(verbatim: "Content").dsTextStyle(.bodyM) }
  } footer: {
    DSButton("Continue") {}
  }
}
