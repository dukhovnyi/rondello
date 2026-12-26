import DesignSystem
import SwiftUI

/// The thin line between rows that share one card.
struct ListDivider: View {
  var body: some View {
    Rectangle()
      .fill(Color.ds.border.default)
      .frame(height: CGFloat.ds.border.hairline)
  }
}

#Preview {
  ListDivider().padding()
}
