import IssueReporting
import Observation
import SwiftUINavigation

/// Two value pages between Welcome and the first question.
@Observable
public final class IntroModel: HashableObject {
  public enum Page: Int, CaseIterable, Hashable, Sendable {
    case yourGym
    case longRun
  }

  public var page: Page = .yourGym
  public var onContinue: () -> Void = unimplemented("IntroModel.onContinue")

  public init() {}

  public func continueButtonTapped() {
    switch page {
    case .yourGym: page = .longRun
    case .longRun: onContinue()
    }
  }
}
