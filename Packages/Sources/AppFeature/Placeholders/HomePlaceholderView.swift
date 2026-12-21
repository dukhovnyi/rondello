import DesignSystem
import SwiftUI

/// Stand-in for the main tab shell. Delete when `MainTabCoordinator` lands.
struct HomePlaceholderView: View {
  let displayName: String?

  var body: some View {
    VStack(spacing: CGFloat.ds.spacing.xl) {
      DSLogo(.lockupStacked, height: 112)
      Text(displayName.map { "Welcome back, \($0)." } ?? "Your program is on its way.")
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.secondary)
    }
  }
}

#Preview {
  HomePlaceholderView(displayName: "Alex")
}
