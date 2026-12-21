import Models

public enum UserClientError: Error, Equatable, Sendable {
  /// The operation needs the local user, but `ensureUser()` has not created it yet.
  case userNotFound
}
