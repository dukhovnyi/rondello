import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
import GRDB
import GymClient
import GymClientLive
import LocalDatabase
import Models
import TestSupport
import Testing

@Suite(.dependencies { $0.date.now = .mockNow })
struct GymClientLiveTests {
  let client = GymClient.live(database: .inMemory())

  @Test func noGymsInitially() async throws {
    #expect(try await client.fetchGyms().isEmpty)
    #expect(try await client.fetchGym(Gym.mock().id) == nil)
  }

  @Test(arguments: GymTemplate.allCases)
  func savedGymRoundTripsWithEquipment(template: GymTemplate) async throws {
    let gym = Gym.mock(template: template)
    let saved = try await client.saveGym(gym)

    expectNoDifference(saved, gym)
    let fetched = try await client.fetchGym(gym.id)
    expectNoDifference(fetched, gym)
  }

  @Test func savingAgainReplacesEquipmentAndBumpsUpdatedAt() async throws {
    var gym = try await client.saveGym(.mock(template: .raceReady))
    gym.equipment = [.rower, .dumbbells]
    gym.name = "Home"
    let later = Date.mockNow.addingTimeInterval(60)

    let saved = try await withDependencies { $0.date.now = later } operation: {
      try await client.saveGym(gym)
    }

    #expect(saved.updatedAt == later)
    let fetched = try #require(try await client.fetchGym(gym.id))
    #expect(fetched.equipment == [.rower, .dumbbells])
    #expect(fetched.name == "Home")
    #expect(fetched.createdAt == .mockNow)
  }

  @Test func emptyGymKeepsNoEquipment() async throws {
    let gym = try await client.saveGym(.mock(template: .empty))
    #expect(try await client.fetchGym(gym.id)?.equipment == [])
  }

  @Test func gymsAreListedOldestFirst() async throws {
    _ = try await client.saveGym(.mock(id: UUID(2), name: "Newer", at: .mockNow.addingTimeInterval(10)))
    _ = try await client.saveGym(.mock(id: UUID(1), name: "Older", at: .mockNow))
    #expect(try await client.fetchGyms().map(\.name) == ["Older", "Newer"])
  }

  @Test func lastChosenGymIsTheMostRecentChoice() async throws {
    let box = try await client.saveGym(.mock(id: UUID(1), name: "Box"))
    let hotel = try await client.saveGym(.mock(id: UUID(2), name: "Hotel"))
    #expect(try await client.lastChosenGymID() == nil)

    for (offset, gym) in [box, hotel, box].enumerated() {
      try await withDependencies { $0.date.now = .mockNow.addingTimeInterval(Double(offset) * 86_400) } operation: {
        try await client.chooseGym(gym.id)
      }
    }
    #expect(try await client.lastChosenGymID() == box.id)

    // Editing a gym is not choosing it, and keeps the choice.
    _ = try await client.saveGym(hotel)
    _ = try await client.saveGym(box)
    #expect(try await client.lastChosenGymID() == box.id)
  }

  @Test func deletedGymIsNotOfferedAsLastChosen() async throws {
    let box = try await client.saveGym(.mock(id: UUID(1)))
    let hotel = try await client.saveGym(.mock(id: UUID(2)))
    try await client.chooseGym(box.id)
    try await withDependencies { $0.date.now = .mockNow.addingTimeInterval(60) } operation: {
      try await client.chooseGym(hotel.id)
    }

    try await client.deleteGym(hotel.id)

    #expect(try await client.lastChosenGymID() == box.id)
  }

  @Test func deletedGymDisappearsButItsRowsStay() async throws {
    let database = AppDatabase.inMemory()
    let client = GymClient.live(database: database)
    let box = try await client.saveGym(.mock(id: UUID(1), template: .hotel))
    let hotel = try await client.saveGym(.mock(id: UUID(2)))
    let later = Date.mockNow.addingTimeInterval(60)

    try await withDependencies { $0.date.now = later } operation: {
      try await client.deleteGym(box.id)
    }

    #expect(try await client.fetchGyms() == [hotel])
    #expect(try await client.fetchGym(box.id) == nil)
    let id = box.id.rawValue.uuidString.lowercased()
    let (deletedAt, equipmentCount) = try await database.read { db in
      try (
        Date.fetchOne(db, sql: "SELECT deletedAt FROM gym WHERE id = ?", arguments: [id]),
        Int.fetchOne(db, sql: "SELECT COUNT(*) FROM gymEquipment WHERE gymID = ?", arguments: [id])
      )
    }
    #expect(deletedAt == later)
    #expect(equipmentCount == box.equipment.count)
  }

  @Test func deletingAnUnknownGymDoesNothing() async throws {
    let box = try await client.saveGym(.mock())
    try await client.deleteGym(Gym.ID(UUID(99)))
    #expect(try await client.fetchGyms() == [box])
  }
}
