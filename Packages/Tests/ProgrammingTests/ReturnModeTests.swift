import Foundation
import Models
import Programming
import Testing

struct ReturnModeTests {
  let engine: WorkoutEngine

  init() throws {
    engine = try .bundled()
  }

  @Test(arguments: TrainingGoal.allCases, TrainingSchedule.sessionMinutesOptions)
  func everyReturnWeekIsValidInEveryGym(goal: TrainingGoal, minutes: Int) throws {
    for gym in GymTemplate.choices + [.empty] {
      let caps = try returnWorkouts(goal: goal, days: 3, minutes: minutes, gym: gym, count: 12)
        .map { try #require($0.blocks.map(\.rpeCap).max()) }
      #expect(caps[0..<6].allSatisfy { $0 <= 6 } && caps[6...].allSatisfy { $0 <= 7 }, "\(gym)")
    }
  }

  @Test func firstWeeksHaveNoAmrapForTimeOrJumps() throws {
    for plan in try returnWorkouts(goal: .functionalFitness, days: 3, count: 6) {
      #expect(plan.blocks.allSatisfy { $0.format != .amrap && $0.format != .forTime })
      for id in plan.blocks.flatMap(\.items).compactMap(\.exerciseID) {
        #expect(engine.content.exercise(id)?.patterns.contains(.jump) == false, "\(id)")
      }
    }
  }

  @Test func firstWeekIsHalfTheVolumeWithLongRest() throws {
    let plan = try #require(returnWorkouts(goal: .hybrid, days: 3, count: 1).first)
    #expect(plan.blocks.map(\.rounds) == [2, 5])
    #expect(plan.blocks.last?.restSeconds == 120)
  }

  @Test func endsAfterFourWeeksOfWork() throws {
    let plans = try returnWorkouts(goal: .hybrid, days: 3, count: 13)
    #expect(plans.prefix(12).allSatisfy { $0.mode == .returning })
    #expect(plans.last?.mode == .standard)
  }

  @Test func fourthSessionInAWeekIsRefusedAtFirst() throws {
    var history: [Workout] = []
    for day in 0..<3 {
      let request = request(days: 5, history: history, now: .day(Double(day)))
      history.append(try #require(engine.build(request).plan).workout(at: request.now))
    }
    #expect(engine.build(request(days: 5, history: history, now: .day(3))) == .rest(.weeklyLimit))
    #expect(engine.build(request(days: 5, history: history, now: .day(7))).plan != nil)
  }

  @Test(arguments: [(13.0, WorkoutPlan.Mode.standard), (14, .returning), (200, .returning)])
  func aGapInTrainingStartsReturnMode(days: Double, mode: WorkoutPlan.Mode) throws {
    let last = try #require(engine.build(.fixture()).plan).workout(at: .day(0))
    let plan = try #require(engine.build(.fixture(history: [last], now: .day(days))).plan)
    #expect(plan.mode == mode)
  }

  @Test(arguments: [(30.0, 6), (120, 12)])
  func shortBreakNeedsTwoWeeksAndLongOneFour(gap: Double, sessions: Int) throws {
    var history = [try #require(engine.build(.fixture()).plan).workout(at: .day(0))]
    var returning = 0
    for session in 0..<14 {
      let now = Date.day(gap + Double(session) * 7 / 3)
      let plan = try #require(engine.build(.fixture(history: history, now: now)).plan)
      if plan.mode == .returning { returning += 1 }
      history.append(plan.workout(at: now))
    }
    #expect(returning == sessions)
  }

  // MARK: Helpers

  private func request(
    goal: TrainingGoal = .hybrid,
    days: Int,
    minutes: Int = 60,
    gym: GymTemplate = .raceReady,
    history: [Workout],
    now: Date
  ) -> WorkoutRequest {
    .fixture(
      goal: goal, experience: .experienced, breakLength: .overTwoYears, days: days, minutes: minutes,
      gym: gym, history: history, now: now, seed: UInt64(history.count)
    )
  }

  private func returnWorkouts(
    goal: TrainingGoal,
    days: Int,
    minutes: Int = 60,
    gym: GymTemplate = .raceReady,
    count: Int
  ) throws -> [WorkoutPlan] {
    var history: [Workout] = []
    for session in 0..<count {
      let request = request(
        goal: goal, days: days, minutes: minutes, gym: gym, history: history, now: .day(Double(session) * 7 / 3)
      )
      let plan = try #require(engine.build(request) { Issue.record("\($0) \(gym) \(session)") }.plan)
      history.append(plan.workout(at: request.now))
    }
    return history.compactMap(\.plan)
  }
}
