import Dependencies
import DependenciesTestSupport
import LoggerClient
import Models
import PlanClient
@testable import PlanFeature
import TestSupport
import Testing

@MainActor
struct WorkoutPartModelTests {
  private struct Failure: Error {}
  private let squat = WorkoutItem(exerciseID: "back_squat", name: "Back squat", amount: 5, unit: .reps)

  @Test func loadsHowToDoTheExercises() async throws {
    let info = MovementInfo(id: "back_squat", summary: "Sit down and stand up.")
    let block = try #require(WorkoutPlan.mock.blocks.first)
    let model = withDependencies {
      $0.planClient.movementInfo = { items in Dictionary(uniqueKeysWithValues: items.map { ($0, info) }) }
    } operation: {
      WorkoutPartModel(part: .block(block))
    }
    await model.task()
    #expect(model.info == [squat: info])
  }

  @Test func theListStaysWithoutDescriptions() async throws {
    let model = withDependencies {
      $0.logger.log = { _ in }
      $0.planClient.movementInfo = { _ in throw Failure() }
    } operation: {
      WorkoutPartModel(part: .warmUp(WorkoutPlan.mock.warmUp))
    }
    await model.task()
    #expect(model.info.isEmpty)
    #expect(model.part.items.map(\.name) == ["Row"])
  }

  @Test func textsOfEachPart() throws {
    var warmUp = WorkoutPlan.mock.warmUp
    warmUp.rampUp = "Back squat"
    #expect(WorkoutPart.warmUp(warmUp).notes.count == 2)
    #expect(WorkoutPart.warmUp(warmUp).instructions == nil)
    #expect(WorkoutPart.coolDown(WorkoutPlan.mock.coolDown).notes.isEmpty)
    let block = WorkoutPart.block(try #require(WorkoutPlan.mock.blocks.first))
    #expect(block.name == "Squat strength")
    #expect(block.minutes == 18)
    #expect(block.instructions == "5 sets · rest 2 min")
    #expect(block.notes.count == 1)
  }
}
