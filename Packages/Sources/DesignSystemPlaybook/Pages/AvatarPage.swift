import DesignSystem
import SwiftUI

struct AvatarPage: View {
  var body: some View {
    PlaybookSection("States", note: "Without a name it shows a person icon.") {
      HStack(spacing: CGFloat.ds.spacing.l) {
        DSAvatar(name: "Alex")
        DSAvatar(name: nil)
      }
    }
  }
}

#Preview {
  ScrollView { AvatarPage().padding() }.background(Color.ds.bg.canvas)
}
