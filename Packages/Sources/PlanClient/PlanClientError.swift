public enum PlanClientError: Error, Equatable {
  /// This start is not possible (any more): a session is still open, or the day's sessions are used up.
  case alreadyStarted
  /// The session was finished, closed on its own, or can no longer be cancelled.
  case closed
}
