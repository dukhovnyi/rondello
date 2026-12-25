import Dependencies
import IssueReporting
import LoggerClient
import Models
import Observation
import PlanClient
import SwiftUINavigation

/// The exercises of one part of a workout, with how to do them.
@Observable
public final class WorkoutPartModel: HashableObject, Identifiable {
  public let part: WorkoutPart
  /// Empty until loaded. Names and doses come from the workout itself, so the list never waits.
  public private(set) var info: [WorkoutItem: MovementInfo] = [:]

  public var onClose: () -> Void = unimplemented("WorkoutPartModel.onClose")

  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.planClient) private var planClient

  public init(part: WorkoutPart) {
    self.part = part
  }

  public func task() async {
    do {
      info = try await planClient.movementInfo(part.items)
    } catch is CancellationError {
      return
    } catch {
      // Descriptions are a help, not the workout: the list stays useful without them.
      logger.error("Loading exercise descriptions failed: \(error)", category: .persistence)
    }
  }

  public func doneButtonTapped() {
    onClose()
  }
}
