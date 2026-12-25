import SwiftUINavigation

public enum TodayAlertAction: Equatable, Sendable {
  case retryWithoutGym
  case cancelStart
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

  public static var confirmCancelStart: Self {
    AlertState {
      TextState("Cancel this start?")
    } actions: {
      ButtonState(role: .destructive, action: .cancelStart) {
        TextState("Cancel the start")
      }
      ButtonState(role: .cancel) {
        TextState("Keep training")
      }
    } message: {
      TextState("It won't count, and you can start again today. The next workout may have other exercises.")
    }
  }

  public static var cancelStartTooLate: Self {
    AlertState {
      TextState("This start can't be cancelled any more")
    } actions: {
      ButtonState(role: .cancel) {
        TextState("OK")
      }
    } message: {
      TextState("You can cancel within 10 minutes. Tap Finish when you are done.")
    }
  }

  public static var cancelStartFailed: Self {
    AlertState {
      TextState("Couldn't cancel the start")
    } actions: {
      ButtonState(action: .cancelStart) {
        TextState("Try again")
      }
      ButtonState(role: .cancel) {
        TextState("Keep training")
      }
    } message: {
      TextState("Your workout is still saved.")
    }
  }
}
