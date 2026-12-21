import DesignSystem
import Models
import SwiftUI

/// Stand-in for `OnboardingFeature`. Delete when that module lands.
struct OnboardingPlaceholderView: View {
  let progress: OnboardingProgress
  let onGetStarted: () -> Void

  var body: some View {
    VStack(spacing: CGFloat.ds.spacing.xl) {
      DSLogo(.lockupStacked, height: 112)
      Text("Next step: \(progress.nextStep?.rawValue ?? "done")")
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.secondary)
      DSButton("Get started", action: onGetStarted)
    }
    .padding(CGFloat.ds.spacing.xl)
  }
}

#Preview {
  OnboardingPlaceholderView(progress: .notStarted) {}
}
