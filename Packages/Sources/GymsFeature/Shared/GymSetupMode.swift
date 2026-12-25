/// Where the gym setup screens are shown. Changes only the texts.
public enum GymSetupMode: Sendable {
  /// The first gym, during or right after onboarding.
  case firstGym
  /// Figma `19a`, `19b`: one more gym, added from the Gyms tab in two steps.
  case newGym
}
