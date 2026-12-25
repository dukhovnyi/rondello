/// Where a profile step is shown. Changes only the button: the answer is saved the same way.
public enum StepMode: Sendable {
  /// One of the onboarding steps: "Continue" to the next one.
  case onboarding
  /// Opened from Profile or Today to change one answer: "Save" and go back.
  case editing
}
