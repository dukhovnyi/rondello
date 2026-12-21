import Dependencies
import Foundation
import Models

extension Gym {
  public static func mock(
    id: UUID = UUID(100),
    name: String = "Box Poblenou",
    template: GymTemplate = .raceReady,
    equipment: Set<Equipment>? = nil,
    at date: Date = .mockNow
  ) -> Self {
    Gym(id: ID(id), name: name, template: template, equipment: equipment, createdAt: date, updatedAt: date)
  }
}
