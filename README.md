# Rondello

A native iOS app that builds functional-fitness workouts (strength, metcon and race-style engine work)
for the equipment of a specific gym. Workouts are put together on the device from templates, rules and
an exercise library, so the app works offline and needs no account.

`RONDA` is the working name: the Xcode project, scheme and code use it. The name on the Home Screen is Rondello.

**Status:** early prototype. The training content has not been reviewed by a coach yet.

| Works now | Not built yet |
|---|---|
| Onboarding: goal, experience, schedule, limitations, baseline tests | Progress tab (placeholder) |
| Gyms with an equipment checklist, switching between gyms | Logging weights and results, automatic progression |
| Check-in, today's workout, block-by-block progress, review | Swapping an exercise during a workout |
| Plan tab: past sessions and a forecast of the coming weeks | Timers inside blocks |
| Step-by-step guide for every exercise | Backend, sync, accounts, subscriptions, analytics |

## Getting started

Requires Xcode 27 (the project uses the `project.xcproj` format). Supports iOS 17 and later.

1. Open `RONDA.xcodeproj`. Xcode fetches the Swift packages and may ask you to trust their macros.
2. Run the **RONDA** scheme for the app, or **Playbook** for the design-system catalog.

Run the tests from `Packages/`:

```bash
xcodebuild test -scheme Packages-Package -destination 'platform=iOS Simulator,name=iPhone 16,OS=18.5' -skipMacroValidation
```

Use this device and OS: the snapshots were recorded on them. The `RONDA` scheme has no test action.

## Architecture

Clean Architecture with MVVM-C. The Xcode app target is a thin composition root; everything else lives
in one local Swift package, `Packages/`, split into small targets.

```mermaid
flowchart TD
  App["RONDA app target"] --> AppFeature
  App --> Live["LiveDependencies → *ClientLive"]
  AppFeature --> Features["Onboarding · Gyms · Plan · Settings features"]
  Features --> Clients["*Client interfaces"]
  Features --> UI["DesignSystem · EquipmentUI"]
  Clients --> Models
  Live -. implements .-> Clients
  Live --> DB["LocalDatabase (GRDB)"]
  Live --> Programming
  Live --> Library["ExerciseLibrary (JSON)"]
  Programming --> Models
  Library --> Models
```

| Layer | Targets | Responsibility |
|---|---|---|
| Composition root | `RONDA/` | `@main`; links the live clients |
| Navigation shell | `AppFeature` | App, tab and flow coordinators |
| Features | `OnboardingFeature`, `GymsFeature`, `PlanFeature`, `SettingsFeature` | Views and their view models |
| UI | `DesignSystem`, `EquipmentUI` | Tokens, components, equipment glyphs |
| Client interfaces | `UserClient`, `GymClient`, `PlanClient`, `AppUsageClient`, `AppIconClient`, `LoggerClient` | Side effects as structs of closures |
| Live clients | `*ClientLive`, `LocalDatabase` | Storage and system services |
| Domain | `Models`, `Programming`, `ExerciseLibrary` | Entities, workout engine, training content |
| Tools | `TestSupport`, `DesignSystemPlaybook` | Fixtures and the component catalog; not in the app |

Rules that keep the layers apart:

- Dependencies point inward. Only the app target and tests link a `*Live` target.
- Features never import each other. A coordinator in `AppFeature` connects them through closures.
- `Models` and `Programming` know nothing about SwiftUI, storage or dependency injection.
- Time, identifiers, storage and logging go through a dependency, so tests control them.

### Navigation

Navigation is state. Coordinators own the flow, the selected tab and the `NavigationStack` paths; a view
model owns its own sheets and alerts as an optional `Destination` enum. A screen appears because state
changed, which makes transitions testable without UI.

### How a workout is built

1. The user taps Start and answers how they feel. Warning signs or a headache stop here with advice to rest.
2. `PlanClient` passes the profile, gym equipment, history, date and seed to `WorkoutEngine`.
3. `SessionPlanner` picks the session theme and templates, then `WorkoutBuilder` fills their slots with
   exercises that fit the gym, the level and the limitations.
4. `WorkoutValidator` checks the result. If it fails, the user gets an easy workout without equipment.
5. The workout is saved as a snapshot, so later content or gym changes never alter it.

The same input and seed always give the same workout.

## Key technical decisions

| Decision | Why |
|---|---|
| Workouts come from templates and rules, not an LLM | Works offline, repeatable and testable, no backend or API keys |
| Exercises are picked on the day, after the check-in | The workout reflects how the person feels today and the gym they are in |
| Training content is one versioned JSON file in the app | Content is separate from code and can later be updated without a release |
| Every built workout passes a validator | A bug in the rules must not reach the user as an unsafe plan |
| GRDB (SQLite) for storage | Explicit, tested migrations; each write is one transaction |
| Offline first; progress is saved after every tap | Losing a workout log is the worst failure for this app |
| A database that fails to open is an error, never a temporary in-memory store | Writes that silently vanish would lose data |
| Gyms, workouts and the user profile use client-made UUIDs, soft deletion and a sync state | Sync can be added later without rebuilding these tables |
| Plain `@Observable` view models with Point-Free libraries, not TCA | Testable state and dependencies with less framework |
| Clients are structs of closures, split into interface and live targets | Features compile without storage code; tests override only what they use |
| Swift 6 language mode in every target | Data races are caught at compile time |
| System tab bar (Liquid Glass on iOS 26 and later) | Native behavior for free; the active workout shows above it on iOS 26.1+, and as a badge on Today before that |
| Three-layer color tokens: primitive, semantic, component | Dark mode and palette changes stay inside `DesignSystem` |

## Tests

Swift Testing covers the engine, view models, coordinators, live clients (on an in-memory database) and
migrations. Each Playbook page, the catalog of design-system components, has snapshot tests in light and dark.

## Repository

```
RONDA/          app entry point and icons
Playbook/       design-system catalog app
Packages/       all modules and their tests
docs/           product context, engine specification, training library notes (in Ukrainian)
.claude/skills/ conventions for each area: architecture, navigation, storage, testing, design
CLAUDE.md       project rules
```

More detail:

- [Product context and decision log](docs/Project%20context.md)
- [Workout engine specification](docs/engine-spec.md)
- [Training library and return-after-a-break rules](docs/README.md)
- [Reference workouts](docs/engine-examples.md)
