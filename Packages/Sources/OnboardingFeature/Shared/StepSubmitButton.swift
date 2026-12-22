import DesignSystem
import SwiftUI

/// The main button of a profile step.
struct StepSubmitButton: View {
  let mode: StepMode
  let action: () async -> Void

  var body: some View {
    switch mode {
    case .onboarding:
      DSButton("Continue") { Task { await action() } }
    case .editing:
      DSButton("Save", trailingSystemImage: "checkmark") { Task { await action() } }
    }
  }
}

#Preview {
  VStack {
    StepSubmitButton(mode: .onboarding) {}
    StepSubmitButton(mode: .editing) {}
  }
  .padding()
}
