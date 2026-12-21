import DesignSystem
import SwiftUI

public struct WelcomeView: View {
  let model: WelcomeModel

  public init(model: WelcomeModel) {
    self.model = model
  }

  public var body: some View {
    VStack(spacing: 0) {
      DSLogo(.wordmark, height: 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, CGFloat.ds.spacing.s)

      hero
        .frame(maxHeight: .infinity)
        .padding(.vertical, CGFloat.ds.spacing.s)

      VStack(spacing: CGFloat.ds.spacing.m) {
        Text("Train the gym you're in.")
          .dsTextStyle(.display1)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
        Text("A weekly plan built around the equipment your gym actually has.")
          .dsTextStyle(.bodyL)
          .foregroundStyle(Color.ds.text.secondary)
      }
      .multilineTextAlignment(.center)
      .padding(.bottom, CGFloat.ds.spacing.xl)

      DSButton("Get started") { model.getStartedButtonTapped() }
        .padding(.bottom, CGFloat.ds.spacing.l)
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .background(Color.ds.bg.canvas)
  }

  /// Photo slot (placeholder in Figma) with the yellow X multiplied over it.
  private var hero: some View {
    ZStack {
      Rectangle()
        .fill(Color.ds.bg.sunken)
        .aspectRatio(300.0 / 450.0, contentMode: .fit)
      Image("WelcomeX", bundle: .module)
        .resizable()
        .scaledToFit()
        .frame(maxWidth: 250)
        .padding(.horizontal, CGFloat.ds.spacing.xl)
        .blendMode(.multiply)
    }
    .accessibilityHidden(true)
  }
}

#Preview {
  WelcomeView(model: WelcomeModel())
}
