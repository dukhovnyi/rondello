import DesignSystem
import SwiftUI

struct WorkoutAccessoryPage: View {
  var body: some View {
    PlaybookSection("States", note: "In the app the time runs and the system draws the glass.") {
      strip("Engine & Strength", message: "Block 2 of 4 · Upper-body superset", time: "12:34")
      strip("Engine & Strength", message: "No blocks left", time: "1:02:20")
      strip("Recovery walk", message: "About 20 min, easy pace", time: "8:10")
    }
    PlaybookSection("Minimized", note: "Next to the tab button after scrolling down.") {
      strip("Engine & Strength", message: "Block 2 of 4 · Upper-body superset", time: "12:34")
        .frame(width: 250)
    }
  }

  private func strip(_ title: LocalizedStringKey, message: LocalizedStringKey, time: String) -> some View {
    DSWorkoutAccessory(title: title, message: message, timer: Text(verbatim: time)) {}
      .frame(height: 48)
      .background(Color.ds.bg.surface, in: Capsule())
  }
}

#Preview {
  ScrollView { WorkoutAccessoryPage().padding() }.background(Color.ds.bg.canvas)
}
