import SwiftUINavigation

public enum GymSaveFailedAlertAction: Equatable, Sendable {
  case retry
}

extension AlertState where Action == GymSaveFailedAlertAction {
  /// Shown when the gym could not be written to the device. Everything stays on screen.
  public static var gymSaveFailed: Self {
    AlertState {
      TextState("Couldn't save your gym")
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
