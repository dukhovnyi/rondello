---
name: coordinator-navigation
description: State-driven MVVM-C navigation with Point-Free swift-navigation and case paths - coordinators owning NavigationStack paths and flows, view models owning their own sheets and alerts, delegate closures between them, deep links. Use whenever adding a screen transition, sheet, alert, confirmation dialog, flow, tab, or deep link.
---

# Navigation: MVVM-C, state-driven

Navigation is **data**. A screen appears because some optional/enum state became non-nil, and goes away
because it became nil. This makes navigation testable (`#expect(coordinator.path.count == 2)`) and deep
links trivial (build the state, done). "Coordinator" here is an `@Observable` state holder, not a UIKit-style
object that pushes view controllers.

## Who owns what

| Navigation | Owner | Mechanism |
|---|---|---|
| Alert, confirmation dialog, sheet that belongs to one screen (e.g. Swap exercise from Strength logging) | screen's **ViewModel** | `var destination: Destination?` (`@CasePathable` enum) |
| Push/pop within a flow (onboarding steps, plan → workout → log result) | flow's **Coordinator** | `var path: [Path]` + `NavigationStack(path:)` |
| Switching flows (onboarding → main, paywall gate), tabs | **AppCoordinator** / `MainTabCoordinator` | `var flow: Flow` enum, `var selectedTab` |
| Cross-feature hops (Today → Switch gym sheet from GymsFeature) | parent coordinator in `AppFeature` | delegate closure from child model |

Rule of thumb: if a screen can decide it alone and the result returns to the same screen, the view model owns it.
If it means "what comes next in the journey", the coordinator owns it.

## View model talks up via delegate closures

```swift
import IssueReporting

@MainActor @Observable
final class GoalModel: HashableObject {
  var selected: TrainingGoal?
  var onContinue: (TrainingGoal) -> Void = unimplemented("GoalModel.onContinue")

  func continueButtonTapped() {
    guard let selected else { return }
    onContinue(selected)
  }
}
```

`unimplemented` makes a forgotten wiring fail loudly in tests and debug builds. View models never import
other features and never know which screen comes next.

## Coordinator template

```swift
import CasePaths
import SwiftUINavigation

@MainActor @Observable
final class OnboardingCoordinator {
  @CasePathable @dynamicMemberLookup
  enum Path: Hashable {
    case startingPoint(StartingPointModel)
    case schedule(ScheduleModel)
    case limitations(LimitationsModel)
  }

  let root: GoalModel
  var path: [Path] = []
  var onFinished: (OnboardingResult) -> Void = unimplemented("OnboardingCoordinator.onFinished")

  private var draft = OnboardingDraft()

  init() {
    root = GoalModel()
    bind(root)
  }

  private func bind(_ model: GoalModel) {
    model.onContinue = { [weak self] goal in
      guard let self else { return }
      draft.goal = goal
      let next = withDependencies(from: self) { StartingPointModel(goal: goal) }
      bind(next)
      path.append(.startingPoint(next))
    }
  }

  private func bind(_ model: StartingPointModel) {
    model.onContinue = { [weak self] startingPoint in
      guard let self else { return }
      draft.startingPoint = startingPoint
      let next = withDependencies(from: self) { ScheduleModel() }
      bind(next)
      path.append(.schedule(next))
    }
  }
  // One bind(_:) per child type. All wiring lives in the coordinator, never in views.
}
```

Child models in `Path` conform to `HashableObject` (identity-based `Hashable` from swift-navigation).

```swift
struct OnboardingCoordinatorView: View {
  @Bindable var coordinator: OnboardingCoordinator

  var body: some View {
    NavigationStack(path: $coordinator.path) {
      GoalView(model: coordinator.root)
        .navigationDestination(for: OnboardingCoordinator.Path.self) { path in
          switch path {
          case let .startingPoint(model): StartingPointView(model: model)
          case let .schedule(model): ScheduleView(model: model)
          case let .limitations(model): LimitationsView(model: model)
          }
        }
    }
  }
}
```

## View-model-owned destinations

```swift
@MainActor @Observable
final class StrengthLoggingModel {
  @CasePathable @dynamicMemberLookup
  enum Destination {
    case swapExercise(SwapExerciseModel)
    case alert(AlertState<AlertAction>)
  }
  enum AlertAction { case confirmDiscard }

  var destination: Destination?

  func swapButtonTapped(for exercise: Exercise) {
    destination = .swapExercise(withDependencies(from: self) { SwapExerciseModel(exercise: exercise) })
  }
}

// View
.sheet(item: $model.destination.swapExercise) { SwapExerciseView(model: $0) }
.alert($model.destination.alert) { action in model.alertButtonTapped(action) }
```

`$model.destination.swapExercise` works because `Destination` is `@CasePathable` and SwiftUINavigation adds
dynamic member lookup on bindings to optional enums. Use `AlertState`/`ConfirmationDialogState` (testable values)
instead of building `Alert` in the view.

## Flow switching at the root

```swift
@MainActor @Observable
final class AppCoordinator {
  @CasePathable @dynamicMemberLookup
  enum Flow { case launching, onboarding(OnboardingCoordinator), main(MainTabCoordinator) }
  var flow: Flow = .launching

  func task() async { /* read profile via client, then set flow */ }
  func handle(_ link: DeepLink) { /* build state for the target screen */ }
}
```

## Deep links

`enum DeepLink` in `AppFeature`, parsed from URL / notification / quick action. `handle(_:)` builds the
whole state tree (select tab, set path, set destination). Never navigate by side effect or `NotificationCenter`.
Test: `coordinator.handle(.workout(id))` then assert on state.

## Don'ts

- No `NavigationLink(destination:)` with eagerly built views; use value-based `navigationDestination`.
- No `@State var isPresented` booleans for anything that carries data; use optional state.
- No navigation decisions inside `View` bodies.
- No singleton router / `EnvironmentObject` router.
- No storing SwiftUI views in models.

Note: `@dynamicMemberLookup` on `@CasePathable` enums gives optional accessors (`path.last?.schedule`,
`model.destination?.alert`), which keeps tests and bindings short. Add it to every navigation enum.
