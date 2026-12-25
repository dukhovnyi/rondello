import Models
import SwiftUI

extension Equipment {
  public var title: LocalizedStringKey {
    switch self {
    case .rower: "Rower"
    case .skiErg: "SkiErg"
    case .airBike: "Air bike"
    case .bikeErg: "BikeErg"
    case .treadmill: "Treadmill"
    case .runningRoute: "Running route"
    case .jumpRope: "Jump rope"
    case .sledPush: "Sled push"
    case .sledPull: "Sled pull"
    case .wallBall: "Wall ball"
    case .wallBallTarget: "Wall-ball target"
    case .sandbag: "Sandbag"
    case .farmersHandles: "Farmers handles"
    case .barbell20: "Barbell 20 kg"
    case .barbell15: "Barbell 15 kg"
    case .bumperPlates: "Bumper plates"
    case .fractionalPlates: "Fractional plates"
    case .squatRack: "Squat rack"
    case .bench: "Bench"
    case .dumbbells: "Dumbbells"
    case .kettlebells: "Kettlebells"
    case .slamBall: "Slam ball"
    case .weightVest: "Weight vest"
    case .landmine: "Landmine"
    case .pullUpBar: "Pull-up bar"
    case .rings: "Rings"
    case .climbingRope: "Climbing rope"
    case .ghd: "GHD"
    case .plyoBox: "Plyo box"
    case .parallettes: "Parallettes"
    case .abMat: "AbMat"
    case .freeWall: "Free wall"
    case .resistanceBands: "Resistance bands"
    }
  }
}
