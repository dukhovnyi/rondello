import DesignSystem
import SwiftUI

struct FeaturedCardPage: View {
  var body: some View {
    PlaybookSection("States", note: "One per screen: the item in use. Long names wrap beside the ring.") {
      DSFeaturedCard(
        tag: "Active",
        title: "Box Poblenou",
        detail: "Race-ready · 27 items",
        hint: "Your plan is built for this gym"
      ) {}
      DSFeaturedCard(
        tag: "Active",
        title: "Functional Fitness Barcelona Centre",
        detail: "Functional box · 27 items",
        hint: "Your plan is built for this gym"
      ) {}
    }
  }
}

#Preview {
  ScrollView { FeaturedCardPage().padding() }.background(Color.ds.bg.canvas)
}
