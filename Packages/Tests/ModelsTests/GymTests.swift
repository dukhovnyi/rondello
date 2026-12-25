import Foundation
import Models
import TestSupport
import Testing

struct GymTests {
  @Test func everyGroupHasEquipmentAndEveryItemOneGroup() {
    let grouped = EquipmentGroup.allCases.flatMap(Equipment.inGroup)
    #expect(grouped.count == Equipment.allCases.count)
    #expect(Set(grouped) == Set(Equipment.allCases))
    for group in EquipmentGroup.allCases {
      #expect(!Equipment.inGroup(group).isEmpty, "\(group) is empty")
    }
  }

  @Test func raceReadyTemplateHasRaceStations() {
    let equipment = GymTemplate.raceReady.equipment
    #expect(equipment.isSuperset(of: [.sledPush, .sledPull, .skiErg, .wallBall, .rower]))
  }

  @Test func everyOfferedTypeStartsWithEquipment() {
    #expect(GymTemplate.choices.count == 6)
    for template in GymTemplate.choices {
      #expect(!template.equipment.isEmpty, "\(template) is empty")
    }
  }

  @Test func onlyRetiredTemplatesAreNotOffered() {
    #expect(Set(GymTemplate.allCases).subtracting(GymTemplate.choices) == [.hotelOrHome, .empty])
  }

  /// Stored in the database: a changed value would turn saved gyms into `.empty`.
  @Test func templateRawValuesAreStable() {
    #expect(GymTemplate.allCases.map(\.rawValue) == [
      "functionalBox", "raceReady", "commercialGym", "hotel", "home", "outdoors", "hotelOrHome", "empty",
    ])
  }

  @Test func emptyTemplateHasNothing() {
    #expect(GymTemplate.empty.equipment.isEmpty)
  }

  @Test func newGymStartsWithTemplateEquipment() {
    #expect(Gym.mock(template: .hotelOrHome).equipment == GymTemplate.hotelOrHome.equipment)
  }

  @Test func reapplyingSameTemplateKeepsManualTicks() {
    var gym = Gym.mock(template: .raceReady)
    gym.equipment.remove(.sandbag)
    gym.apply(.raceReady)
    #expect(!gym.equipment.contains(.sandbag))
  }

  @Test func switchingTemplateResetsEquipment() {
    var gym = Gym.mock(template: .raceReady)
    gym.equipment.remove(.sandbag)
    gym.apply(.functionalBox)
    #expect(gym.template == .functionalBox)
    #expect(gym.equipment == GymTemplate.functionalBox.equipment)
  }

  @Test func equipmentRawValuesAreFigmaIDs() {
    #expect(Equipment.airBike.rawValue == "air_bike")
    #expect(Equipment.squatRack.rawValue == "rack")
    #expect(Equipment.freeWall.rawValue == "wall_space")
  }

  @Test func stepsAreNumberedOneToSeven() {
    #expect(OnboardingStep.allCases.map(\.number) == Array(1...7))
    #expect(OnboardingStep.goal.number == 1)
    #expect(OnboardingStep.baselineTests.number == 7)
  }
}
