import Foundation
import Tagged

/// A gym the user trains at. Plans only use equipment listed here.
public struct Gym: Identifiable, Hashable, Codable, Sendable {
  public typealias ID = Tagged<Gym, UUID>

  public let id: ID
  public var name: String
  /// Template the gym started from; kept so a later template change can be detected.
  public var template: GymTemplate
  public var equipment: Set<Equipment>
  public let createdAt: Date
  public var updatedAt: Date

  public init(
    id: ID,
    name: String,
    template: GymTemplate,
    equipment: Set<Equipment>? = nil,
    createdAt: Date,
    updatedAt: Date
  ) {
    self.id = id
    self.name = name
    self.template = template
    self.equipment = equipment ?? template.equipment
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }

  /// Switches template; resets the equipment only when the template actually changes,
  /// so a user's manual ticks survive going back and forward.
  public mutating func apply(_ newTemplate: GymTemplate) {
    guard newTemplate != template else { return }
    template = newTemplate
    equipment = newTemplate.equipment
  }
}
