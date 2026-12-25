import DesignSystem
import SwiftUI

struct SwitcherPillPage: View {
  var body: some View {
    PlaybookSection("States", note: "Long values are cut, the label never is.") {
      DSSwitcherPill("Training at", value: "Box Poblenou", systemImage: "mappin.circle") {}
      DSSwitcherPill(
        "Training at",
        value: "A gym with a very long name in Barcelona",
        systemImage: "mappin.circle"
      ) {}
      DSSwitcherPill(value: "Add a gym", systemImage: "mappin.circle", showsChevron: false) {}
    }
  }
}

#Preview {
  ScrollView { SwitcherPillPage().padding() }.background(Color.ds.bg.canvas)
}
