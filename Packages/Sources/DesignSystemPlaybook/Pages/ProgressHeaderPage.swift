import DesignSystem
import SwiftUI

struct ProgressHeaderPage: View {
  @State private var step = 3
  @State private var total = 7
  @State private var hasBack = true
  @State private var backTapCount = 0

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        DSProgressHeader(step: step, total: total, onBack: hasBack ? { backTapCount += 1 } : nil)
        Text(verbatim: "Back tapped \(backTapCount)×").dsTextStyle(.bodyS).foregroundStyle(Color.ds.text.secondary)
      }
      PlaybookControls {
        Stepper(value: $step, in: 0...total) { Text(verbatim: "Step \(step)") }
        Stepper(value: $total, in: 1...12) { Text(verbatim: "Total \(total)") }
        Toggle(isOn: $hasBack) { Text(verbatim: "Back button") }
      }
      .onChange(of: total) { _, newValue in step = min(step, newValue) }
      PlaybookSection("Onboarding steps") {
        ForEach(1...7, id: \.self) { step in
          DSProgressHeader(step: step, total: 7) {}
        }
      }
      PlaybookSection("Edge cases") {
        PlaybookState("No back button") { DSProgressHeader(step: 2, total: 7) }
        PlaybookState("Not started (0/5)") { DSProgressHeader(step: 0, total: 5) {} }
        PlaybookState("Three steps") { DSProgressHeader(step: 2, total: 3) {} }
      }
    }
  }
}

#Preview {
  ScrollView { ProgressHeaderPage().padding() }.background(Color.ds.bg.canvas)
}
