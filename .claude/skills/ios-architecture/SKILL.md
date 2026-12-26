---
name: ios-architecture
description: Clean Architecture + MVVM-C module map for the Rondello iOS app. Use when deciding where code belongs, adding an SPM target, editing Package.swift, reviewing imports between modules, or when a change crosses layers (feature, domain, data, app).
---

# iOS architecture: Clean Architecture + MVVM-C on SPM

The goal is that every piece of logic can be tested without a simulator, every feature can be built and
previewed alone, and the persistence/backend choice can change without touching features.

## Layers and the dependency rule

```
App (Xcode target)          composition root: @main, live dependencies, entitlements
  └─ AppFeature             root coordinator, tab shell, deep-link routing
       └─ <X>Feature        Views + ViewModels + Coordinator of one flow
            ├─ DesignSystem         Rondello tokens and components (UI only)
            ├─ <X>Client            dependency interfaces ("ports")
            ├─ Programming          pure domain engine (plan rules, substitutions, progression)
            └─ Models               entities and value types
Data (*Live targets)        implementations of clients: DB, Supabase, StoreKit/RevenueCat
```

Arrows point inward only. Concretely:

| Target | May import | Must not import |
|---|---|---|
| `Models` | Foundation, Tagged, IdentifiedCollections | anything else |
| `Programming` | Models | SwiftUI, Dependencies, any client |
| `<X>Client` | Models, Dependencies, DependenciesMacros | SwiftUI, other clients' Live |
| `<X>ClientLive` | its Client, Models, 3rd-party SDKs | features, DesignSystem |
| `DesignSystem` | SwiftUI | Models, clients, features |
| `EquipmentUI` | Models, SwiftUI | clients, features |
| `<X>Feature` | Models, Programming, Clients, DesignSystem, EquipmentUI, SwiftUINavigation | other features, any `*Live` |
| `AppFeature` | all features | any `*Live` |
| App target | AppFeature + all `*Live` | — |

Features never import each other. Cross-feature movement goes through a coordinator in a parent module
(usually `AppFeature`) via delegate closures. See the `coordinator-navigation` skill.

## How Clean Architecture maps to Point-Free style

- **Entities** → `Models`: structs, `Tagged` IDs (`typealias ID = Tagged<Self, UUID>`), `Codable`, `Sendable`, `Equatable`.
- **Use cases** → two kinds:
  - Pure rules (generate week from template, substitute exercise, cap load increase) are plain functions or
    structs in `Programming`. No dependencies, no async, exhaustively unit-tested.
  - Orchestration that combines several side effects (e.g. "switch gym → rebuild plan → persist → track")
    is a `@DependencyClient` in its own `<X>Client` target whose live value composes other clients.
  - Do **not** create a use case that only forwards one call to one client. The view model calls the client directly.
- **Repositories / gateways** → `@DependencyClient` structs of `@Sendable` closures (not protocols).
  Interface and live implementation live in separate targets (`GymClient` / `GymClientLive`) so features
  compile fast and never see SDKs.
- **Presentation** → `@MainActor @Observable final class <Screen>Model` + `struct <Screen>View`.
- **Coordinators** → `@MainActor @Observable final class <Flow>Coordinator` that owns navigation state
  for a flow and wires child models together.

## Module map (MVP, phase 1)

```
Packages/Sources/
  Models/                 Gym, Equipment, Exercise, WorkoutTemplate, WeekPlan, SetLog, PR, UserProfile
  Programming/            WorkoutBuilder, SubstitutionTable, ProgressionRules, WorkoutValidator, ReturnModeRules
  ExerciseLibrary/        bundled JSON of exercises, templates, substitutions + loader (pure, resources)
  GymClient/ + Live       gyms and equipment CRUD
  PlanClient/ + Live      build today's workout on Start (WorkoutBuilder, then WorkoutValidator) and persist it
  WorkoutLogClient/ + Live  offline-first journal, drafts, history, PRs
  AuthClient/ + Live      Supabase auth
  PurchasesClient/ + Live RevenueCat/StoreKit 2
  AnalyticsClient/ + Live event tracking
  DesignSystem/           tokens, typography, components, category glyphs
  EquipmentUI/            names and glyphs of gym equipment, shared by features
  OnboardingFeature/      goal, starting point, schedule, limitations, baseline tests
  GymsFeature/            add gym, equipment checklist, switch gym
  PlanFeature/            today, week plan, swap exercise
  WorkoutFeature/         strength logging, metcon timer, log result
  ProgressFeature/        progress, exercise history
  PaywallFeature/
  SettingsFeature/
  AppFeature/             AppCoordinator, MainTabCoordinator, DeepLink
  TestSupport/            fixtures (.mock values), snapshot helpers
```

Do not add phase-2+ modules (photo scan, HealthKit, WorkoutKit, social) until the phase-1 threshold in
`docs/Project context.md` is met. If asked, say so before doing it.

## Package.swift rules

- One package, many targets; a product per target that the app or another package consumes.
- `swiftLanguageModes: [.v6]` for every target.
- UI targets (`*Feature`, `AppFeature`, `DesignSystem`) may use `swiftSettings: [.defaultIsolation(MainActor.self)]`
  (Swift 6.2). Keep `Models`, `Programming`, clients nonisolated.
- Each target with logic has a matching `<Target>Tests` test target.
- Pin Point-Free packages with `from:` on the current major version; check the latest release before bumping.

Template for adding a feature target: see [package-snippets.md](package-snippets.md).

## Decision checklist when placing code

1. Does it touch the outside world (disk, network, time, randomness, OS service)? → a dependency client.
2. Is it a training rule or calculation? → `Programming`, pure, with tests.
3. Is it screen state or user-intent handling? → the screen's view model.
4. Does it decide *which screen comes next* across screens? → the flow's coordinator.
5. Is it a reusable visual element? → `DesignSystem`, no domain types.
6. Is it shared fake data? → `TestSupport` (`static let mock`), never in production targets.
