import SwiftUINavigation

extension AlertState where Action == EditGymModel.AlertAction {
  static var editSaveFailed: Self {
    AlertState {
      TextState("Couldn't save your gym")
    } actions: {
      ButtonState(action: .retrySave) { TextState("Try again") }
      ButtonState(role: .cancel) { TextState("Cancel") }
    } message: {
      TextState("Nothing you entered was lost. Please try again.")
    }
  }

  static var discardChanges: Self {
    AlertState {
      TextState("Discard changes?")
    } actions: {
      ButtonState(role: .destructive, action: .confirmDiscard) { TextState("Discard") }
      ButtonState(role: .cancel) { TextState("Keep editing") }
    } message: {
      TextState("The gym stays as it was.")
    }
  }

  static func deleteGym(name: String, isActive: Bool) -> Self {
    AlertState {
      TextState("Delete \(name)?")
    } actions: {
      ButtonState(role: .destructive, action: .confirmDelete) { TextState("Delete gym") }
      ButtonState(role: .cancel) { TextState("Cancel") }
    } message: {
      isActive
        ? TextState("Your plan is built for this gym. You'll need to choose another one.")
        : TextState("Its equipment list is deleted too.")
    }
  }

  static var deleteFailed: Self {
    AlertState {
      TextState("Couldn't delete the gym")
    } actions: {
      ButtonState(action: .confirmDelete) { TextState("Try again") }
      ButtonState(role: .cancel) { TextState("Cancel") }
    } message: {
      TextState("Nothing was changed. Please try again.")
    }
  }
}
