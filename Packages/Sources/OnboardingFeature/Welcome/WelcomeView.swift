import DesignSystem
import SwiftUI

public struct WelcomeView: View {
  let model: WelcomeModel

  public init(model: WelcomeModel) {
    self.model = model
  }

  public var body: some View {
    VStack(spacing: 0) {
      DSLogo(.lockupStacked, height: 190)
        .frame(maxHeight: .infinity)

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
      .padding(.bottom, 18)

      DSButton("Get started") { model.getStartedButtonTapped() }
        .padding(.bottom, CGFloat.ds.spacing.l)
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .background(Color.ds.bg.canvas)
  }
}

#Preview {
  WelcomeView(model: WelcomeModel())
}
