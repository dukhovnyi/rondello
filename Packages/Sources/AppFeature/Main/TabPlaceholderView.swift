import DesignSystem
import SwiftUI

/// Stand-in for a tab's root screen until its feature exists.
struct TabPlaceholderView: View {
  let title: LocalizedStringKey

  var body: some View {
    Text(title)
      .dsTextStyle(.display2)
      .foregroundStyle(Color.ds.text.primary)
      .accessibilityAddTraits(.isHeader)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(Color.ds.bg.canvas)
  }
}

#Preview {
  TabPlaceholderView(title: "Today")
}
