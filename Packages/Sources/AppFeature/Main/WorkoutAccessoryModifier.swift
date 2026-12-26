import Models
import PlanFeature
import SwiftUI

/// The running workout above the tab bar. When the user scrolls down, the bar shrinks and the strip moves next to it.
struct WorkoutAccessoryModifier: ViewModifier {
  let workout: Workout?
  let action: () -> Void

  func body(content: Content) -> some View {
    // iOS 26.0 can't switch the strip off without rebuilding the tabs, so it gets the badge.
    if #available(iOS 26.1, *) {
      content
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory(isEnabled: workout != nil) {
          if let workout {
            ActiveWorkoutAccessory(workout: workout, action: action)
          }
        }
    } else if #available(iOS 26.0, *) {
      content.tabBarMinimizeBehavior(.onScrollDown)
    } else {
      content
    }
  }
}
