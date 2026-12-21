import IssueReporting
import Observation
import SwiftUINavigation

@Observable
public final class WelcomeModel: HashableObject {
  public var onGetStarted: () -> Void = unimplemented("WelcomeModel.onGetStarted")

  public init() {}

  public func getStartedButtonTapped() {
    onGetStarted()
  }
}
