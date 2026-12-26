---
name: feature-scaffold
description: Scaffold a new screen or feature end to end for the Rondello iOS app - ViewModel, View, coordinator wiring, client usage, previews and tests - following MVVM-C with Point-Free libraries. Use when the user asks to build, add or implement a screen, a flow, or a feature module (e.g. Equipment checklist, Metcon timer, Swap exercise).
argument-hint: "<Feature> <Screen>"
---

# Scaffold a feature

Input: feature module and screen name, e.g. `GymsFeature EquipmentChecklist`. If a Figma frame exists,
read it first via the Figma MCP and follow `rondello-design-system`.

## Steps

1. **Locate.** Confirm the target module exists (see `ios-architecture`). If it is a new module, add the target
   and its test target to `Packages/Package.swift`.
2. **Model the state first.** Write the domain types the screen needs in `Models` (or reuse). Value types,
   `Tagged` IDs, `IdentifiedArrayOf` for lists.
3. **Clients.** List every side effect. Reuse existing clients; add endpoints to a client interface if needed
   (and to its `previewValue`). Follow `dependency-clients`.
4. **ViewModel** `Sources/<Feature>/<Screen>/<Screen>Model.swift` from [templates.md](templates.md).
   - `@MainActor @Observable final class`.
   - Public state as stored `var`s; derived state as computed properties.
   - One method per user intent; `async` if it awaits, so tests can `await` it.
   - Loading on appear: `func task() async`, called from `.task { await model.task() }`.
   - Errors become state (`var destination = .alert(...)` or an inline error state), never `print`.
   - Outward events are delegate closures defaulting to `unimplemented(...)`.
   - Own sheets/alerts through `destination` (see `coordinator-navigation`).
5. **View** `<Screen>View.swift`.
   - `@Bindable var model: <Screen>Model`. No logic beyond layout and formatting.
   - Only `DesignSystem` tokens and components. No hex colors, no magic numbers.
   - Every interactive element has an accessibility label; supports Dynamic Type.
   - `#Preview` with `prepareDependencies` or `withDependencies` overriding what the preview needs.
6. **Wire into the coordinator.** Add a `Path` case or destination, a `bind(_:)` for the delegate closures.
7. **Tests** `Tests/<Feature>Tests/<Screen>ModelTests.swift` (see `swift-testing`):
   - happy path, empty state, error path, each delegate closure fires with the right value;
   - navigation state changes (destination set/cleared);
   - for anything touching the workout log: the draft is saved and nothing is lost on failure.
8. **Analytics.** If the screen is part of onboarding, plan generation, logging or paywall, add the typed event.
9. **Build & test**: `swift build` for the package, `swift test --filter <Feature>Tests` (or the Xcode scheme).
   Report what ran and the result.

## Definition of done

- Compiles in Swift 6 mode without warnings.
- No imports that break the dependency rule.
- Preview renders with preview dependencies, no network.
- Tests for every public method of the model pass.
- Strings are English and ready for localization (`String(localized:)` / string catalog).
