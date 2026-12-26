import DesignSystem
import Models
import SwiftUI

/// The strip above the tab bar while a workout is going on and another tab is open.
public struct ActiveWorkoutAccessory: View {
  private let workout: Workout
  private let action: () -> Void

  public init(workout: Workout, action: @escaping () -> Void) {
    self.workout = workout
    self.action = action
  }

  public var body: some View {
    DSWorkoutAccessory(
      title: "\(workout.title)",
      message: "\(workout.currentStep)",
      timer: Text(workout.startedAt, style: .timer),
      action: action
    )
  }
}

#Preview {
  ActiveWorkoutAccessory(workout: .preview) {}
    .frame(height: 48)
}
