import Foundation
import Tagged

/// A gym the user trains at. Equipment, address and the rest arrive with `GymsFeature`.
public struct Gym: Identifiable, Hashable, Codable, Sendable {
  public typealias ID = Tagged<Gym, UUID>

  public let id: ID
  public var name: String

  public init(id: ID, name: String) {
    self.id = id
    self.name = name
  }
}
