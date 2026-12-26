import DesignSystem
import GymClient
import Models
import SwiftUI

/// Figma `11g Warning sign` and `11l Headache`: why there is no workout, and what to do instead.
struct CheckInRestView: View {
  let model: CheckInModel
  let reason: RestReason

  var body: some View {
    DSStepScreen(title: title, titleStyle: .display3) {
      DSBanner(
        message: message,
        kind: reason == .warningSign ? .warning : .info,
        systemImage: reason == .warningSign ? "exclamationmark.triangle" : "info.circle"
      )
    } footer: {
      if reason.allowsWalk {
        DSButton("Go for a walk", trailingSystemImage: "figure.walk") { Task { await model.walkButtonTapped() } }
          .disabled(model.isStarting)
        DSButton("Rest today", variant: .outline, trailingSystemImage: nil) { model.restButtonTapped() }
      } else {
        DSButton(model.session == .workout ? "Skip today's workout" : "Rest today", trailingSystemImage: nil) { model.restButtonTapped() }
      }
      if reason == .warningSign || reason == .headache {
        DSButton("Change my answer", variant: .ghost, trailingSystemImage: nil) { model.changeAnswerButtonTapped() }
      }
    }
    .disabled(model.isStarting)
  }

  private var title: LocalizedStringKey {
    switch reason {
    case .warningSign: "No training today"
    case .headache, .weeklyLimit, .easingBackIn: "Better to rest today"
    }
  }

  private var message: LocalizedStringKey {
    switch reason {
    case .warningSign:
      """
      Don't train with chest pain, dizziness or fever. If chest pain is strong or doesn't pass, call \
      emergency services. Rondello can't tell what causes it; a doctor can.
      """
    case .headache:
      "Rest, or take an easy walk outside. A walk counts as a session. If the headache is sudden or strong, talk to a doctor."
    case .weeklyLimit:
      "You're easing back in, so the first weeks have up to 3 workouts in 7 days. An easy walk is fine."
    case .easingBackIn:
      "In your first weeks back we build one workout a day. An easy walk is fine."
    }
  }
}

#Preview("Warning") {
  CheckInRestView(model: CheckInModel(gymID: Gym.preview.id), reason: .warningSign)
}

#Preview("Headache") {
  CheckInRestView(model: CheckInModel(gymID: Gym.preview.id), reason: .headache)
}
