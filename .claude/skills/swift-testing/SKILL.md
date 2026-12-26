---
name: swift-testing
description: Testing conventions for the Rondello iOS app - Swift Testing for view models, coordinators and domain rules, swift-dependencies overrides, CustomDump diffs, controlled clocks/dates/UUIDs, snapshot tests for UI. Use when writing, fixing or reviewing tests, or when adding logic that needs tests.
---

# Testing

Logic without tests is not done. Tests run without a simulator wherever possible (`swift test` on the package).

## What to test, where

| Code | Test type | Target |
|---|---|---|
| `Programming` rules (plan builder, substitutions, progression caps, validator, return mode) | pure unit, table-driven `@Test(arguments:)` | `ProgrammingTests` |
| View models | unit with dependency overrides | `<Feature>Tests` |
| Coordinators | unit: drive delegate closures, assert `path`/`flow`/`destination` | `<Feature>Tests`, `AppFeatureTests` |
| Live clients | integration against in-memory DB / local stubs | `<X>ClientLiveTests` |
| DS components, key screens | snapshot (`swift-snapshot-testing`) | `DesignSystemTests`, `<Feature>SnapshotTests` |
| Migrations | open old fixture DB, migrate, assert data intact | `<X>ClientLiveTests` |

## Conventions

- Swift Testing only (`import Testing`, `@Test`, `#expect`, `#require`). No new XCTest except snapshot helpers if needed.
- Mark suites that touch view models `@MainActor`.
- Name tests by behavior: `saveFailureKeepsDraft`, not `testSave2`.
- Compare structured values with `expectNoDifference(_:_:)` (CustomDump) for readable diffs.
- One behavior per test; arrange via `withDependencies { … } operation: { Model() }`.
- Override **only** what the test expects to be called. The `@DependencyClient` `testValue` fails the test
  on any unexpected call; that is how we catch hidden side effects.
- Fixed time/ids: suite traits from `DependenciesTestSupport`:
  ```swift
  @Suite(.dependencies {
    $0.date.now = Date(timeIntervalSince1970: 1_767_225_600)
    $0.uuid = .incrementing
    $0.calendar = Calendar(identifier: .gregorian)
  })
  ```
- Time-based logic (metcon timer, EMOM, autosave debounce): inject `\.continuousClock`; use `TestClock`
  and `await clock.advance(by: .seconds(60))`, or `ImmediateClock` when timing is irrelevant. Never real sleeps.
- Shared mutable capture across `@Sendable` closures: `LockIsolated`.
- Fixtures: `static let mock` / `static func mock(…)` on models in `TestSupport`; deterministic, no randomness.

## Coordinator test pattern

```swift
@MainActor
@Test func goalThenStartingPointPushesSchedule() throws {
  let coordinator = withDependencies { _ in } operation: { OnboardingCoordinator() }
  coordinator.root.selected = .hybrid
  coordinator.root.continueButtonTapped()
  let startingPoint = try #require(coordinator.path.last?.startingPoint)
  startingPoint.selected = .returningAfterBreak(years: 10)
  startingPoint.continueButtonTapped()
  #expect(coordinator.path.count == 2)
  #expect(coordinator.path.last?.is(\.schedule) == true)
}
```

## Domain rule pattern (table-driven)

```swift
@Test(arguments: [
  (previous: 40.0, proposed: 50.0, expected: 44.0),   // capped at +10%
  (previous: 40.0, proposed: 42.0, expected: 42.0),
  (previous: 0.0,  proposed: 60.0, expected: 20.0),   // no history → conservative start
])
func loadIncreaseIsCapped(previous: Double, proposed: Double, expected: Double) {
  #expect(ProgressionRules.default.clamp(proposed: proposed, previous: previous) == expected)
}
```
(The numbers are illustrative; real caps live in `ProgressionRules` and are set by the owner.)

## Snapshot tests

- `assertSnapshot(of: view, as: .image(layout: .device(config: .iPhone13)))`, light; add dark and
  `.accessibility3` Dynamic Type variants for components.
- Record on a fixed simulator/OS listed in the test README; CI must use the same.
- Never re-record to make a failing test pass without looking at the diff and saying why it changed.

## Running

- Fast loop: `swift test --filter <Target>Tests` inside `Packages/`.
- Full: Xcode test plan for the app scheme.
- After a failure, re-run only the failing tests while fixing; run the full suite before declaring done.
