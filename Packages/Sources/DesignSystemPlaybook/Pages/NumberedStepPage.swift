import DesignSystem
import SwiftUI

struct NumberedStepPage: View {
  var body: some View {
    PlaybookSection("Steps") {
      VStack(spacing: CGFloat.ds.spacing.m) {
        DSNumberedStep(1, "Stand tall.")
        DSNumberedStep(2, "Squat until your hip crease is below the knee. Keep your chest up and heels down.")
      }
    }
  }
}

#Preview {
  ScrollView { NumberedStepPage().padding() }.background(Color.ds.bg.canvas)
}
