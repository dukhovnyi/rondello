/// What a movement trains. Raw values match `training-content.json`.
public enum MovementPattern: String, CaseIterable, Codable, Sendable {
  case squat, lunge, hinge
  case pushHorizontal = "push_h"
  case pushVertical = "push_v"
  case pullHorizontal = "pull_h"
  case pullVertical = "pull_v"
  case core, carry, jump, sled
  case fullBody = "full_body"
  /// Cyclic engine work: rowing, running, cycling.
  case mono
}
