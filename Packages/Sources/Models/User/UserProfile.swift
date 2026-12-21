import Foundation
import Tagged

/// The person using the app on this device.
///
/// There is exactly one local profile. It is created on first launch, before any sign-in,
/// so the app works fully offline; a remote account is linked to it later.
public struct UserProfile: Identifiable, Hashable, Codable, Sendable {
  public typealias ID = Tagged<UserProfile, UUID>

  public let id: ID
  public var displayName: String?
  public var unitSystem: UnitSystem
  /// The gym the plan is built for. `nil` until the user adds one.
  public var homeGymID: Gym.ID?
  public let createdAt: Date
  public var updatedAt: Date

  public init(
    id: ID,
    displayName: String? = nil,
    unitSystem: UnitSystem = .metric,
    homeGymID: Gym.ID? = nil,
    createdAt: Date,
    updatedAt: Date
  ) {
    self.id = id
    self.displayName = displayName
    self.unitSystem = unitSystem
    self.homeGymID = homeGymID
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
}
