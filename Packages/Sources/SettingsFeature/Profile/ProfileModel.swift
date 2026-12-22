import Dependencies
import IssueReporting
import LoggerClient
import Models
import Observation
import SwiftUINavigation
import UserClient

/// Shows who is training and the answers their plan is built from.
@Observable
public final class ProfileModel: HashableObject {
  public enum State: Equatable {
    case loading
    case loaded(UserProfile, TrainingProfile)
    case failed
  }

  /// An answer the user can change from here.
  public enum Field: CaseIterable, Sendable {
    case goal, schedule, returnMode, limitations
  }

  public private(set) var state: State = .loading
  /// Asks to edit one answer, starting from the given profile.
  public var onEdit: (Field, TrainingProfile) -> Void = unimplemented("ProfileModel.onEdit")

  @ObservationIgnored @Dependency(\.userClient) private var userClient
  @ObservationIgnored @Dependency(\.logger) private var logger

  public init() {}

  public func task() async {
    await load()
  }

  public func retryButtonTapped() async {
    state = .loading
    await load()
  }

  public func rowTapped(_ field: Field) {
    guard case let .loaded(_, training) = state else { return }
    onEdit(field, training)
  }

  /// Shows an answer that was just saved elsewhere.
  public func trainingProfileSaved(_ training: TrainingProfile) {
    guard case let .loaded(user, _) = state else { return }
    state = .loaded(user, training)
  }

  private func load() async {
    do {
      let user = try await userClient.ensureUser()
      let training = try await userClient.fetchTrainingProfile()
      state = .loaded(user, training)
    } catch is CancellationError {
      // The screen went away while loading; it loads again next time.
    } catch {
      logger.error("Loading the profile failed: \(error)", category: .persistence)
      state = .failed
    }
  }
}
