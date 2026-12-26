import SwiftUI

/// Standard Rondello button: uppercase title and an optional trailing icon (arrow by default).
///
/// ```swift
/// DSButton("Continue") { model.continueButtonTapped() }
/// DSButton("Start", variant: .accent, size: .small) { … }
/// ```
public struct DSButton: View {
  private let title: LocalizedStringKey
  private let variant: DSButtonStyle.Variant
  private let size: DSButtonStyle.Size
  private let trailingSystemImage: String?
  private let action: () -> Void

  public init(
    _ title: LocalizedStringKey,
    variant: DSButtonStyle.Variant = .primary,
    size: DSButtonStyle.Size = .large,
    trailingSystemImage: String? = "arrow.right",
    action: @escaping () -> Void
  ) {
    self.title = title
    self.variant = variant
    self.size = size
    self.trailingSystemImage = trailingSystemImage
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      HStack(spacing: CGFloat.ds.spacing.s) {
        Text(title)
        // Large buttons keep the title on the left, with or without an icon (Figma `Button`).
        if size == .large { Spacer(minLength: 0) }
        if let trailingSystemImage {
          Image(systemName: trailingSystemImage)
            .font(.system(size: size == .large ? 16 : 13, weight: .semibold))
            .textCase(nil)
            .accessibilityHidden(true)
        }
      }
    }
    .buttonStyle(.ds(variant, size: size))
  }
}

#Preview("Buttons") {
  ScrollView {
    VStack(spacing: 12) {
      ForEach(DSButtonStyle.Variant.allCases, id: \.self) { variant in
        HStack(spacing: 12) {
          DSButton("Continue", variant: variant) {}
          DSButton("Continue", variant: variant, size: .small) {}
        }
      }
      DSButton("Continue") {}.disabled(true)
    }
    .padding(CGFloat.ds.spacing.margin)
  }
  .background(Color.ds.bg.canvas)
}
