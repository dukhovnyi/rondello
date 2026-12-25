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
  /// What the gym of the workout has.
  private let equipment: Set<Equipment>
  /// Empty until loaded. Names and doses come from the workout itself, so the list never waits.
  public private(set) var info: [WorkoutItem: MovementInfo] = [:]

  public var path: [ExerciseGuide] = []

  public var onClose: () -> Void = unimplemented("WorkoutPartModel.onClose")

  @ObservationIgnored @Dependency(\.logger) private var logger
  @ObservationIgnored @Dependency(\.planClient) private var planClient

  public init(part: WorkoutPart, equipment: Set<Equipment>) {
    self.part = part
    self.equipment = equipment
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

  /// Nothing to open until the descriptions are loaded, or when the library has none for it.
  public func itemTapped(_ item: WorkoutItem) {
    guard path.isEmpty, let info = info[item] else { return }
    path.append(
      ExerciseGuide(item: item, info: info, equipment: info.equipment(in: equipment), partName: part.name)
    )
  }

  public func doneButtonTapped() {
    onClose()
  }
}
