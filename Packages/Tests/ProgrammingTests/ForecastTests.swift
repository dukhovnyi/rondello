import Foundation
import Models
import Programming
import Testing

struct ForecastTests {
  let engine: WorkoutEngine

  init() throws {
    engine = try .bundled()
  }

  /// The forecast is what the user gets when they train on those days.
  @Test(arguments: [nil, BreakLength.allCases.last], [3, 4])
  func matchesTheWorkoutsBuiltLater(breakLength: BreakLength?, days: Int) {
    let request = WorkoutRequest.fixture(breakLength: breakLength, days: days)
    let dates = (0..<12).map { Date.day(Double($0) * 7 / Double(days)) }
    let forecast = engine.forecast(
      profile: request.profile, equipment: request.equipment, history: [], dates: dates
    )
    var history: [Workout] = []
    for (date, preview) in zip(dates, forecast) {
      var next = request
      next.history = history
      next.now = date
      let plan = engine.build(next).plan
      #expect(plan?.title == preview?.title)
      #expect(plan?.blocks.map(\.name) == preview?.blocks.map(\.name))
      if let plan { history.append(plan.workout(at: date)) }
    }
  }
}
