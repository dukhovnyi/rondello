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

extension EquipmentGroup {
  public var title: LocalizedStringKey {
    switch self {
    case .engine: "Engine"
    case .raceStations: "Race stations"
    case .barbell: "Barbell"
    case .freeWeights: "Free weights"
    case .gymnastics: "Gymnastics"
    }
  }

  /// Shorter name for the filter chip.
  public var filterTitle: LocalizedStringKey {
    switch self {
    case .raceStations: "Race"
    default: title
    }
  }
}

extension GymTemplate {
  public var title: LocalizedStringKey {
    switch self {
    case .functionalBox: "Functional box"
    case .raceReady: "Race-ready gym"
    case .hotelOrHome: "Hotel or home"
    case .empty: "Start empty"
    }
  }

  public var detail: LocalizedStringKey {
    switch self {
    case .functionalBox: "Barbells, rig, rowers, bikes"
    case .raceReady: "Sleds, SkiErgs, rowers, wall balls"
    case .hotelOrHome: "Dumbbells and some floor space"
    case .empty: "Tick everything yourself"
    }
  }
}
