---
name: dependency-clients
description: Write and use dependency clients with Point-Free swift-dependencies (@DependencyClient, interface/live split, test and preview values). Use for any side effect - database, network, Supabase, StoreKit/RevenueCat, analytics, clock, date, UUID, logging - and when a test or preview needs to control one.
---

# Dependency clients (swift-dependencies)

Every side effect goes through a client registered in `DependencyValues`. This is the Clean Architecture
"port"; the `*Live` target is the "adapter".

## Rules

1. A client is a `struct` of `@Sendable` closures annotated with `@DependencyClient`. Not a protocol.
2. Interface target `<X>Client` contains: the struct, `TestDependencyKey` conformance (`testValue`, `previewValue`),
   and the `DependencyValues` accessor. No SDK imports.
3. Live target `<X>ClientLive` contains only `extension <X>Client: DependencyKey { static let liveValue = … }`.
4. Endpoints are named after domain intent (`fetchGyms`, `saveDraft`), not transport (`get`, `post`).
5. Endpoints take and return `Models` types. DTOs and SDK types never leave the live target.
6. Built-in dependencies first: `\.date.now`, `\.uuid`, `\.continuousClock`, `\.mainQueue` is not used (no Combine),
   `\.calendar`, `\.locale`, `\.timeZone`, `\.openURL`. Never call `Date()`, `UUID()` or `Task.sleep` directly.
7. `previewValue` returns realistic data from `TestSupport`-like fixtures kept in the interface target
   (`Gym.previewGyms`), so previews never hit network or disk.
8. Clients are stateless from the caller's view. Live state (DB connection, SDK instance) is captured inside `liveValue`.

## Interface template

```swift
import Dependencies
import DependenciesMacros
import Models

@DependencyClient
public struct GymClient: Sendable {
  public var fetchAll: @Sendable () async throws -> [Gym]
  public var save: @Sendable (_ gym: Gym) async throws -> Void
  public var delete: @Sendable (_ id: Gym.ID) async throws -> Void
  public var observeAll: @Sendable () -> AsyncStream<[Gym]> = { .finished }
}

extension GymClient: TestDependencyKey {
  public static let testValue = Self()          // every endpoint fails the test if called unexpectedly
  public static let previewValue = Self(
    fetchAll: { Gym.previewGyms },
    save: { _ in },
    delete: { _ in },
    observeAll: { AsyncStream { $0.yield(Gym.previewGyms) } }
  )
}

extension DependencyValues {
  public var gymClient: GymClient {
    get { self[GymClient.self] }
    set { self[GymClient.self] = newValue }
  }
}
```

`@DependencyClient` generates an unimplemented `testValue` that reports an issue when an endpoint is called
and not overridden. That is the point: tests must declare every side effect they expect.

## Live template

```swift
import Dependencies
import GymClient
import Models

extension GymClient: DependencyKey {
  public static let liveValue: GymClient = {
    let store = GymStore()          // DB/SDK wrapper, internal to this target
    return GymClient(
      fetchAll: { try await store.fetchAll().map(Gym.init(record:)) },
      save: { try await store.upsert(GymRecord($0)) },
      delete: { try await store.delete(id: $0.rawValue) },
      observeAll: { store.observeAll().map { $0.map(Gym.init(record:)) }.eraseToStream() }
    )
  }()
}
```

## Using a client in a view model

```swift
@MainActor @Observable
final class GymsModel {
  var gyms: IdentifiedArrayOf<Gym> = []
  @ObservationIgnored @Dependency(\.gymClient) var gymClient
  @ObservationIgnored @Dependency(\.uuid) var uuid
}
```

Always `@ObservationIgnored` on `@Dependency` inside `@Observable`.

## Child models inherit dependencies

When a model or coordinator creates a child model, create it inside
`withDependencies(from: self) { … } operation: { ChildModel(…) }` so overrides (tests, previews) propagate.

## Clients in this app (MVP)

| Client | Purpose | Live backed by |
|---|---|---|
| `GymClient` | gyms + equipment | local DB, later Supabase sync |
| `ExerciseLibraryClient` | load bundled exercise library | bundled JSON |
| `PlanClient` | preview the next session, start, finish or cancel today's workout | on-device `WorkoutBuilder` → `WorkoutValidator` → local store |
| `WorkoutLogClient` | drafts, logged sets, history, PRs | local DB (offline-first) |
| `AuthClient` | sign in, session | Supabase Auth |
| `PurchasesClient` | offerings, purchase, entitlement stream | RevenueCat + StoreKit 2 |
| `AnalyticsClient` | `track(Event)` with typed events | PostHog or TelemetryDeck (pending) |
| `LoggerClient` | structured logging | `os.Logger` |

Analytics events are an `enum AnalyticsEvent` in `AnalyticsClient`, never free-form strings in features.
