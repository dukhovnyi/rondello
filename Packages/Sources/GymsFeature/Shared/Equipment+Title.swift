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
    case .commercialGym: "Commercial gym"
    case .hotel: "Hotel"
    case .home: "Home"
    case .outdoors: "Outdoors"
    case .hotelOrHome: "Hotel or home"
    case .empty: "Start empty"
    }
  }

  /// Under the checklist title: why these items are already ticked.
  public var checklistHint: LocalizedStringKey {
    switch self {
    case .functionalBox: "Pre-ticked for a functional box. Untick what's missing."
    case .raceReady: "Pre-ticked for a race-ready gym. Untick what's missing."
    case .commercialGym: "Pre-ticked for a commercial gym. Untick what's missing."
    case .hotel: "Pre-ticked for a hotel gym. Untick what's missing."
    case .home: "Pre-ticked for a home gym. Untick what's missing."
    case .outdoors: "Pre-ticked for training outdoors. Untick what's missing."
    case .hotelOrHome: "Pre-ticked for a hotel or home gym. Untick what's missing."
    case .empty: "Tick what you have."
    }
  }
}
