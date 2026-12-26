import DesignSystem
import SwiftUI

struct HeroCardPage: View {
  var body: some View {
    PlaybookSection("States", note: "The card grows with its text; the ring stays in the corner.") {
      DSHeroCard(
        eyebrow: "Welcome to Rondello",
        title: "Where do you train?",
        message: "Your plan is built from the equipment you actually have. Adding a gym takes about 2 minutes."
      )
      DSHeroCard(
        eyebrow: "Gym added · 31 items",
        title: "Ready to build your first week",
        message: "We use your goal, schedule and Box Poblenou equipment."
      )
      DSHeroCard(
        eyebrow: "Monday, 15 Dec",
        title: "Strength & Metcon",
        message: "18:05 – 18:52 · 47 min",
        messageSystemImage: "clock",
        mark: .init(systemImage: "hand.thumbsup", accessibilityLabel: "You liked this workout")
      )
    }
  }
}

#Preview {
  ScrollView { HeroCardPage().padding() }.background(Color.ds.bg.canvas)
}
