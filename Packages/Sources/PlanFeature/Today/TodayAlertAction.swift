import SwiftUINavigation

public enum TodayAlertAction: Equatable, Sendable {
  case retryWithoutGym
}

extension AlertState where Action == TodayAlertAction {
  /// Shown when "No gym?" could not be saved to the device.
  public static var withoutGymFailed: Self {
    AlertState {
      TextState("Couldn't save your choice")
    } actions: {
      ButtonState(action: .retryWithoutGym) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Please try again.")
    }
  }

  /// Stands in for plan generation until it exists.
  public static var planNotAvailable: Self {
    AlertState {
      TextState("Plans aren't ready yet")
    } actions: {
      ButtonState(role: .cancel) {
        TextState("OK")
      }
    } message: {
      TextState("Building a week comes in a later version. Your gym and answers are saved.")
    }
  }
}
