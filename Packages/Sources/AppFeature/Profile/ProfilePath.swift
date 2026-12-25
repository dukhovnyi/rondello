import CasePaths
import OnboardingFeature
import SettingsFeature

/// Profile and the onboarding steps reused to edit its answers.
@CasePathable @dynamicMemberLookup
public enum ProfilePath: Hashable {
  case root(ProfileModel)
  case goal(GoalModel)
  case startingPoint(StartingPointModel)
  case schedule(ScheduleModel)
  case limitations(LimitationsModel)
}
