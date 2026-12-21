import CustomDump
import Dependencies
import DependenciesTestSupport
import Foundation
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

  @Test func savedGymRoundTripsWithEquipment() async throws {
    let gym = Gym.mock(template: .raceReady)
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
}
