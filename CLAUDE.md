# RONDA — iOS app (working name)

Native iOS app that builds functional-fitness programs (strength + metcon + race-style engine work)
for the equipment of a specific gym. Solo project. Product decisions live in `docs/Project context.md`;
do not contradict them without saying so explicitly.

## Stack (fixed)
- Swift 6 language mode, strict concurrency. SwiftUI, Observation (`@Observable`), Swift Concurrency. iOS 17+.
- Architecture: **Clean Architecture + MVVM-C**, with Point-Free libraries instead of hand-rolled infrastructure.
- Modularity: one local SPM package `Packages/` with many small targets. The Xcode app target is a thin shell.
- Point-Free libraries: `swift-dependencies`, `swift-navigation` (SwiftUINavigation), `swift-case-paths`,
  `swift-identified-collections`, `swift-tagged`, `swift-custom-dump`, `swift-snapshot-testing`, `swift-issue-reporting`.
- Tests: Swift Testing (`@Test`, `#expect`) for logic; SnapshotTesting for design-system components and key screens.
- Not TCA. ViewModels are plain `@Observable` classes.

## Skills (load the matching one before writing code)
| Task | Skill |
|---|---|
| Where does this code go? Module boundaries, layers, Package.swift | `ios-architecture` |
| New screen or feature end to end | `feature-scaffold` |
| Navigation, flows, sheets, alerts, deep links | `coordinator-navigation` |
| Any side effect: API, DB, clock, UUID, StoreKit, analytics, LLM | `dependency-clients` |
| UI, colors, fonts, components, Figma → SwiftUI | `ronda-design-system` |
| Writing or fixing tests | `swift-testing` |
| Local storage, workout log, drafts, sync, migrations | `offline-first-persistence` |
| Plan generation, exercise library, substitutions, progression, LLM output | `training-plan-safety` |

## Non-negotiables
1. Dependency rule: Features → Domain/Client interfaces → Models. Nothing imports a `*Live` target except the app target.
2. No side effects outside a dependency client. No `Date()`, `UUID()`, `Task.sleep`, `URLSession`, singletons in features.
3. Navigation is state. Every screen transition is a mutation of a coordinator's or view model's state, so it is testable.
4. Never lose user data: workout log is offline-first with autosave of drafts.
5. The LLM never writes a training plan from scratch. It only selects from the exercise library; deterministic rules validate and clamp.
6. No API keys in the app. LLM and secrets live behind the backend.
7. Do not use the trademarks "CrossFit" or "HYROX" in the app name, icon, or branding.
8. Logic ships with tests. A PR that adds logic without tests is not done.

## Conventions
- Code, identifiers, file names, commits, UI strings: English. Conversation with the owner: Ukrainian.
- One type per file; file name = type name. Feature folders: `Sources/<Feature>Feature/<Screen>/`.
- ViewModel methods are named after user intent: `saveButtonTapped()`, `exerciseSwiped(id:)`, `task()`.
- Prefer value types; `final class` only for `@Observable` models/coordinators.
- No force unwraps outside tests and previews. No `print`; use `Logger` via a dependency.
- Commit messages: imperative, English, `<Area>: <what>` (e.g. `Gyms: add equipment checklist`).
