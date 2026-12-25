import SwiftUINavigation

extension AlertState where Action == GymSaveFailedAlertAction {
  /// Shown when the choice of a gym could not be written to the device. The screen stays open.
  static var chooseGymFailed: Self {
    AlertState {
      TextState("Couldn't change your gym")
    } actions: {
      ButtonState(action: .retry) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Please try again.")
    }
  }
}
