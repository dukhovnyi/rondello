import DesignSystem
import SwiftUI

/// Figma step screens (onboarding, new gym): display title, optional subtitle, scrolling content
/// and a CTA area pinned above the keyboard / home indicator. Progress headers are added by the caller.
public struct DSStepScreen<Content: View, Footer: View>: View {
  private let eyebrow: LocalizedStringKey?
  private let title: LocalizedStringKey
  private let subtitle: LocalizedStringKey?
  private let titleStyle: DSTextStyle
  private let subtitleStyle: DSTextStyle
  private let spacing: CGFloat
  private let content: Content
  private let footer: Footer

  /// - Parameters:
  ///   - eyebrow: Uppercase label above the title ("Step 1 of 2").
  ///   - titleStyle: `Display/L` on most steps; denser screens (equipment checklist) use `Display/M`.
  ///   - spacing: One gap for title, subtitle and content sections, as in Figma's auto layout.
  public init(
    eyebrow: LocalizedStringKey? = nil,
    title: LocalizedStringKey,
    subtitle: LocalizedStringKey? = nil,
    titleStyle: DSTextStyle = .display2,
    subtitleStyle: DSTextStyle = .bodyM,
    spacing: CGFloat = CGFloat.ds.spacing.step,
    @ViewBuilder content: () -> Content,
    @ViewBuilder footer: () -> Footer
  ) {
    self.eyebrow = eyebrow
    self.title = title
    self.subtitle = subtitle
    self.titleStyle = titleStyle
    self.subtitleStyle = subtitleStyle
    self.spacing = spacing
    self.content = content()
    self.footer = footer()
  }

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: spacing) {
        if let eyebrow {
          Text(eyebrow)
            .dsLabelStyle()
            .foregroundStyle(Color.ds.text.secondary)
        }
        Text(title)
          .dsTextStyle(titleStyle)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
        if let subtitle {
          Text(subtitle)
            .dsTextStyle(subtitleStyle)
            .foregroundStyle(Color.ds.text.secondary)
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
