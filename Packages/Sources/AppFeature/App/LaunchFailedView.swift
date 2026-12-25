import DesignSystem
import SwiftUI

struct LaunchFailedView: View {
  let onRetry: () -> Void

  var body: some View {
    VStack(spacing: CGFloat.ds.spacing.xl) {
      DSBanner(
        "Couldn't open your data",
        message: "Your data is safe. Try again, and if this keeps happening, restart Rondello.",
        kind: .warning,
        systemImage: "exclamationmark.triangle"
      )
      DSButton("Try again", action: onRetry)
    }
    .padding(CGFloat.ds.spacing.xl)
  }
}

#Preview {
  LaunchFailedView {}
}
