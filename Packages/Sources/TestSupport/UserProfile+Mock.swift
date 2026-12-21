import Dependencies
import Foundation
import Models

extension UserProfile {
  public static func mock(
    id: UUID = UUID(0),
    displayName: String? = "Alex",
    unitSystem: UnitSystem = .metric,
    homeGymID: Gym.ID? = nil,
    createdAt: Date = .mockNow,
    updatedAt: Date = .mockNow
  ) -> Self {
    UserProfile(
      id: ID(id),
      displayName: displayName,
      unitSystem: unitSystem,
      homeGymID: homeGymID,
      createdAt: createdAt,
      updatedAt: updatedAt
    )
  }

  public static let mock = mock()
}
