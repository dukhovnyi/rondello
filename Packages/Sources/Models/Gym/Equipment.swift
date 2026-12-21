/// One kind of equipment a gym can have. Raw values are the Figma glyph IDs and are persisted.
public enum Equipment: String, CaseIterable, Codable, Sendable {
  // Engine
  case rower
  case skiErg = "skierg"
  case airBike = "air_bike"
  case bikeErg = "bikeerg"
  case treadmill
  case runningRoute = "run_route"
  case jumpRope = "jump_rope"
  // Race stations
  case sledPush = "sled_push"
  case sledPull = "sled_pull"
  case wallBall = "wall_ball"
  case wallBallTarget = "wall_target"
  case sandbag
  case farmersHandles = "farmers"
  // Barbell
  case barbell20 = "barbell_20"
  case barbell15 = "barbell_15"
  case bumperPlates = "bumpers"
  case fractionalPlates = "fractional"
  case squatRack = "rack"
  case bench
  // Free weights
  case dumbbells
  case kettlebells
  case slamBall = "slam_ball"
  case weightVest = "weight_vest"
  case landmine
  // Gymnastics
  case pullUpBar = "pullup_bar"
  case rings
  case climbingRope = "rope"
  case ghd
  case plyoBox = "plyo_box"
  case parallettes
  case abMat = "abmat"
  case freeWall = "wall_space"
  case resistanceBands = "bands"

  public var group: EquipmentGroup {
    switch self {
    case .rower, .skiErg, .airBike, .bikeErg, .treadmill, .runningRoute, .jumpRope:
      .engine
    case .sledPush, .sledPull, .wallBall, .wallBallTarget, .sandbag, .farmersHandles:
      .raceStations
    case .barbell20, .barbell15, .bumperPlates, .fractionalPlates, .squatRack, .bench:
      .barbell
    case .dumbbells, .kettlebells, .slamBall, .weightVest, .landmine:
      .freeWeights
    case .pullUpBar, .rings, .climbingRope, .ghd, .plyoBox, .parallettes, .abMat, .freeWall, .resistanceBands:
      .gymnastics
    }
  }

  public static func inGroup(_ group: EquipmentGroup) -> [Equipment] {
    allCases.filter { $0.group == group }
  }
}
