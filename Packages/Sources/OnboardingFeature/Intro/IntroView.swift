import DesignSystem
import SwiftUI

public struct IntroView: View {
  @Bindable var model: IntroModel

  public init(model: IntroModel) {
    self.model = model
  }

  public var body: some View {
    VStack(spacing: 0) {
      DSLogo(.lockupHorizontal, height: 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .padding(.top, CGFloat.ds.spacing.s)

      TabView(selection: $model.page) {
        page(
          visual: { YourGymVisual() },
          title: "Your gym.\nYour plan.",
          message: "Tick the equipment your gym actually has. Every workout uses only that. Switch gyms or find the rower taken: your week rebuilds around it."
        )
        .tag(IntroModel.Page.yourGym)

        page(
          visual: { LongRunVisual() },
          title: "Train for\nthe long run.",
          message: "Strength, metcon and engine, programmed week by week. A careful start if you're coming back. Every set logged in one tap, so progress is never lost."
        )
        .tag(IntroModel.Page.longRun)
      }
      .tabViewStyle(.page(indexDisplayMode: .never))

      VStack(spacing: CGFloat.ds.spacing.l) {
        DSButton("Continue") { model.continueButtonTapped() }
        PageDots(count: IntroModel.Page.allCases.count, current: model.page.rawValue)
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.bottom, CGFloat.ds.spacing.l)
    }
    .background(Color.ds.bg.canvas)
  }

  private func page<Visual: View>(
    @ViewBuilder visual: () -> Visual,
    title: LocalizedStringKey,
    message: LocalizedStringKey
  ) -> some View {
    VStack(spacing: CGFloat.ds.spacing.xl) {
      visual()
        .padding(CGFloat.ds.spacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
          RoundedRectangle(cornerRadius: CGFloat.ds.radius.card, style: .continuous)
            .fill(Color.ds.bg.sunken)
        )
        .accessibilityHidden(true)
      VStack(spacing: CGFloat.ds.spacing.m) {
        Text(title)
          .dsTextStyle(.display1)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
        Text(message)
          .dsTextStyle(.bodyL)
          .foregroundStyle(Color.ds.text.secondary)
      }
      .multilineTextAlignment(.center)
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.vertical, CGFloat.ds.spacing.l)
  }
}

private struct PageDots: View {
  let count: Int
  let current: Int

  var body: some View {
    HStack(spacing: 6) {
      ForEach(0..<count, id: \.self) { index in
        Capsule(style: .circular)
          .fill(index == current ? Color.ds.text.primary : Color.ds.text.tertiary)
          .frame(width: index == current ? 20 : 6, height: 6)
      }
    }
    .accessibilityElement()
    .accessibilityLabel(Text("Page \(current + 1) of \(count)"))
  }
}

#Preview {
  IntroView(model: IntroModel())
}
