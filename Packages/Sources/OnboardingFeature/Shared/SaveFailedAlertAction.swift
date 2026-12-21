import SwiftUINavigation

public enum SaveFailedAlertAction: Equatable, Sendable {
  case retry
}

extension AlertState where Action == SaveFailedAlertAction {
  /// Shown when an answer could not be written to the device. The answer stays on screen.
  public static var saveFailed: Self {
    AlertState {
      TextState("Couldn't save your answer")
    } actions: {
      ButtonState(action: .retry) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Nothing you entered was lost. Please try again.")
    }
  }
}
