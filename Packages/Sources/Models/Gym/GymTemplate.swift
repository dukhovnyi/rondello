/// Kind of gym: decides which equipment is ticked at first. The user adjusts it in the checklist afterwards.
/// Raw values are persisted: never rename or remove a case.
public enum GymTemplate: String, CaseIterable, Codable, Sendable {
  case functionalBox
  case raceReady
  case commercialGym
  case hotel
  case home
  case outdoors
  /// Not offered any more; gyms saved before hotel and home were split still have it.
  case hotelOrHome
  /// Not offered to the user; the base for gyms whose equipment is set in code.
  case empty

  /// What "What kind of gym is it?" offers, in display order.
  public static let choices: [GymTemplate] = [.functionalBox, .raceReady, .commercialGym, .hotel, .home, .outdoors]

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
    case .commercialGym:
      [
        .rower, .treadmill,
        .barbell20, .bumperPlates, .squatRack, .bench,
        .dumbbells, .kettlebells,
        .pullUpBar, .plyoBox, .freeWall, .resistanceBands,
      ]
    case .hotel:
      [.treadmill, .dumbbells, .bench, .freeWall]
    case .home:
      [.runningRoute, .jumpRope, .dumbbells, .freeWall, .resistanceBands]
    case .outdoors:
      [.runningRoute, .pullUpBar]
    case .hotelOrHome:
      [.dumbbells, .bench, .resistanceBands, .jumpRope]
    case .empty:
      []
    }
  }
}
