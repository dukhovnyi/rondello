/// Starting equipment for a new gym. The user adjusts it in the checklist afterwards.
/// Raw values are persisted.
public enum GymTemplate: String, CaseIterable, Codable, Sendable {
  case functionalBox
  case raceReady
  case hotelOrHome
  case empty

  public var equipment: Set<Equipment> {
    switch self {
    case .functionalBox:
      [
        .rower, .airBike, .bikeErg, .runningRoute, .jumpRope,
        .wallBall, .wallBallTarget, .sandbag,
        .barbell20, .barbell15, .bumperPlates, .fractionalPlates, .squatRack, .bench,
        .dumbbells, .kettlebells, .slamBall, .weightVest,
        .pullUpBar, .rings, .climbingRope, .ghd, .plyoBox, .parallettes, .abMat, .freeWall, .resistanceBands,
      ]
    case .raceReady:
      [
        .rower, .skiErg, .airBike, .treadmill, .runningRoute,
        .sledPush, .sledPull, .wallBall, .wallBallTarget, .sandbag, .farmersHandles,
        .barbell20, .barbell15, .bumperPlates, .squatRack,
        .dumbbells, .kettlebells, .slamBall,
        .pullUpBar, .plyoBox, .freeWall,
      ]
    case .hotelOrHome:
      [.dumbbells, .bench, .resistanceBands, .jumpRope]
    case .empty:
      []
    }
  }
}
