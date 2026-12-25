import Foundation

extension Gym {
  /// For users without a gym: nothing but the floor and a place to run.
  /// A regular gym, so plans, the gym switcher and the equipment checklist need no special case.
  public static func bodyweightAndRunning(id: ID, now: Date) -> Gym {
    Gym(
      id: id,
      name: "Bodyweight & running",
      template: .empty,
      equipment: [.runningRoute],
      createdAt: now,
      updatedAt: now
    )
  }
}
