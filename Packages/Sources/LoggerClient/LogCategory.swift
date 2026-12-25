/// Area of the app a log entry comes from. Add a case per area; free-form strings are not allowed.
public enum LogCategory: String, Sendable {
  case appLaunch
  case onboarding
  case persistence
  case settings
}
