import Models
import Testing

/// Workouts the owner really did, from `docs/engine-examples.md`. The engine has to be able to offer the like.
struct OwnerWorkout: Sendable, CustomTestStringConvertible {
  enum Place: CaseIterable {
    case sledGym, smallGym, home

    var equipment: Set<Equipment> {
      switch self {
      case .sledGym: [.rower, .skiErg, .sledPush, .sledPull, .slamBall, .sandbag, .kettlebells, .plyoBox]
      case .smallGym: [.rower, .bikeErg, .treadmill, .dumbbells, .bench]
      case .home: [.dumbbells]
      }
    }
  }

  let name: String
  let place: Place
  let strength: [Exercise.ID]
  let conditioning: [Exercise.ID]

  var testDescription: String { name }

  /// Safe zone of the left shoulder: no vertical presses.
  static let limitations = Limitations(areas: [.shoulder], shoulderOverheadOnly: true)

  static let all = [
    OwnerWorkout(
      name: "Quarry sprint", place: .sledGym,
      strength: ["db_romanian_deadlift", "sled_pull_station"],
      conditioning: ["row_erg", "ball_slam", "sled_push_station", "sandbag_to_shoulder"]
    ),
    OwnerWorkout(
      name: "Turbine", place: .sledGym,
      strength: ["db_row", "farmers_carry"],
      conditioning: ["row_erg", "sled_push_station", "ball_clean", "sandbag_to_shoulder"]
    ),
    OwnerWorkout(
      name: "Breakthrough", place: .sledGym,
      strength: ["db_romanian_deadlift", "sled_pull_station"],
      conditioning: ["ski_erg", "kb_swing", "ball_clean", "sled_push_station", "sandbag_to_shoulder", "row_erg"]
    ),
    OwnerWorkout(
      name: "Armour-piercing EMOM", place: .sledGym,
      strength: ["db_floor_press", "hollow_hold"],
      conditioning: ["ski_erg", "sled_push_station", "ball_slam", "sandbag_front_squat"]
    ),
    OwnerWorkout(
      name: "Citadel", place: .sledGym,
      strength: ["db_romanian_deadlift", "farmers_carry"],
      conditioning: ["row_erg", "sled_push_station", "ball_clean", "sandbag_to_shoulder"]
    ),
    OwnerWorkout(
      name: "Home restart", place: .smallGym,
      strength: ["db_row", "db_romanian_deadlift", "plank"],
      conditioning: ["row_erg", "db_swing", "bike_erg", "farmers_carry"]
    ),
    OwnerWorkout(
      name: "Reset without extra iron", place: .home,
      strength: ["db_romanian_deadlift", "db_row", "plank"],
      conditioning: ["db_swing", "air_squat", "brisk_walk", "farmers_carry"]
    ),
  ]
}
