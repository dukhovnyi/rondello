import OnboardingFeature
import SettingsFeature
import SwiftUI

struct ProfilePathView: View {
  let path: ProfilePath

  var body: some View {
    switch path {
    case let .root(model): ProfileView(model: model)
    case let .goal(model): GoalView(model: model, mode: .editing)
    case let .startingPoint(model): StartingPointView(model: model, mode: .editing)
    case let .schedule(model): ScheduleView(model: model, mode: .editing)
    case let .limitations(model): LimitationsView(model: model, mode: .editing)
    }
  }
}
