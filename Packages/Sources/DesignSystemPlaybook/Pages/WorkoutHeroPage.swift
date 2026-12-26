import DesignSystem
import SwiftUI

struct WorkoutHeroPage: View {
  var body: some View {
    PlaybookSection("States", note: "In the app the time runs. One ring segment per block, filled when it is done.") {
      hero("0:45", parts: [false, false, false, false])
      hero("12:34", parts: [true, false, false, false])
      hero("1:02:20", parts: [true, false, true, true, true])
      DSWorkoutHero(title: "Recovery walk", timer: Text(verbatim: "8:10"), message: "About 20 min, easy pace")
    }
  }

  private func hero(_ time: String, parts: [Bool]) -> some View {
    DSWorkoutHero(title: "Legs & Metcon", timer: Text(verbatim: time), message: "43 min planned", parts: parts)
  }
}

#Preview {
  ScrollView { WorkoutHeroPage().padding() }.background(Color.ds.bg.canvas)
}
