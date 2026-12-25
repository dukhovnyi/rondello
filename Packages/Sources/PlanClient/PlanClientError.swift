public enum PlanClientError: Error, Equatable {
  /// A workout or a walk was already started today, or one is still open.
  case alreadyStarted
  /// The session was finished, closed on its own, or can no longer be cancelled.
  case closed
}
