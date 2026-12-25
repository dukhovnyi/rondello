import SwiftUINavigation

public enum CheckInAlertAction: Equatable, Sendable {
  case retryStart, retryWalk
}

extension AlertState where Action == CheckInAlertAction {
  public static func startFailed(retry: CheckInAlertAction) -> Self {
    AlertState {
      TextState("Couldn't start")
    } actions: {
      ButtonState(action: retry) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Nothing was saved, and today's start is still yours.")
    }
  }
}
