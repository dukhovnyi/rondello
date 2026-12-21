import DesignSystem
import SwiftUI

struct LaunchView: View {
  var body: some View {
    DSLogo(.lockupStacked, height: 112)
      .accessibilityLabel("Loading")
  }
}

#Preview {
  LaunchView()
}
