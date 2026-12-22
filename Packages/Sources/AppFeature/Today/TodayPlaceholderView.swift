import DesignSystem
import SwiftUI

/// Header of Figma `11 Today`; the session itself arrives with `PlanFeature`.
struct TodayPlaceholderView: View {
  let onProfile: () -> Void

  var body: some View {
    VStack {
      HStack(alignment: .bottom, spacing: CGFloat.ds.spacing.m) {
        Text("Today")
          .dsTextStyle(.display2)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
        Spacer(minLength: 0)
        DSIconButton(systemImage: "person", accessibilityLabel: "Profile", variant: .surface, action: onProfile)
      }
      Spacer()
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.top, CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.ds.bg.canvas)
  }
}

#Preview {
  TodayPlaceholderView {}
}
