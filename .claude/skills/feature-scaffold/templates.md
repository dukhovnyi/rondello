# Templates

Example: `GymsFeature / EquipmentChecklist`.

## ViewModel

```swift
import CasePaths
import Dependencies
import GymClient
import IdentifiedCollections
import IssueReporting
import Models
import SwiftUINavigation

@MainActor @Observable
final class EquipmentChecklistModel: HashableObject {
  @CasePathable @dynamicMemberLookup
  enum Destination {
    case alert(AlertState<AlertAction>)
  }
  enum AlertAction { case retrySave }

  // State
  var gym: Gym
  var items: IdentifiedArrayOf<EquipmentItem> = []
  var isSaving = false
  var destination: Destination?

  // Derived
  var selectedCount: Int { items.filter(\.isAvailable).count }
  var canContinue: Bool { selectedCount > 0 && !isSaving }

  // Delegate
  var onSaved: (Gym) -> Void = unimplemented("EquipmentChecklistModel.onSaved")

  // Dependencies
  @ObservationIgnored @Dependency(\.gymClient) var gymClient
  @ObservationIgnored @Dependency(\.analyticsClient) var analytics

  init(gym: Gym) {
    self.gym = gym
    self.items = IdentifiedArray(uniqueElements: gym.equipment)
  }

  // Intents
  func toggle(_ id: EquipmentItem.ID) {
    items[id: id]?.isAvailable.toggle()
  }

  func quantityChanged(_ id: EquipmentItem.ID, to quantity: Int) {
    items[id: id]?.quantity = max(0, quantity)
  }

  func saveButtonTapped() async {
    isSaving = true
    defer { isSaving = false }
    gym.equipment = Array(items)
    do {
      try await gymClient.save(gym)
      analytics.track(.equipmentSaved(count: selectedCount))
      onSaved(gym)
    } catch {
      destination = .alert(.saveFailed)
    }
  }

  func alertButtonTapped(_ action: AlertAction?) async {
    switch action {
    case .retrySave: await saveButtonTapped()
    case nil: break
    }
  }
}

extension AlertState where Action == EquipmentChecklistModel.AlertAction {
  static let saveFailed = Self {
    TextState("Couldn't save your gym")
  } actions: {
    ButtonState(action: .retrySave) { TextState("Try again") }
    ButtonState(role: .cancel) { TextState("Cancel") }
  } message: {
    TextState("Your changes are kept on this device. Try again.")
  }
}
```

## View

```swift
import DesignSystem
import SwiftUI
import SwiftUINavigation

struct EquipmentChecklistView: View {
  @Bindable var model: EquipmentChecklistModel

  var body: some View {
    ScrollView {
      LazyVStack(spacing: .ds.spacing.s) {
        ForEach(model.items) { item in
          EquipmentRow(item: item) { model.toggle(item.id) }
        }
      }
      .padding(.horizontal, .ds.spacing.margin)
    }
    .background(Color.ds.bg.canvas)
    .safeAreaInset(edge: .bottom) {
      DSPrimaryButton("Continue", isLoading: model.isSaving) {
        Task { await model.saveButtonTapped() }
      }
      .disabled(!model.canContinue)
      .padding(.ds.spacing.margin)
    }
    .navigationTitle(model.gym.name)
    .alert($model.destination.alert) { action in await model.alertButtonTapped(action) }
  }
}

#Preview {
  NavigationStack {
    EquipmentChecklistView(model: EquipmentChecklistModel(gym: .previewHybridGym))
  }
}
```

## Tests

```swift
import CustomDump
import Dependencies
import DependenciesTestSupport
import Testing
@testable import GymsFeature
import Models

@MainActor
@Suite(.dependency(\.analyticsClient, .noop))
struct EquipmentChecklistModelTests {
  @Test func saveCallsClientAndDelegate() async {
    let saved = LockIsolated<Gym?>(nil)
    let model = withDependencies {
      $0.gymClient.save = { saved.setValue($0) }
    } operation: {
      EquipmentChecklistModel(gym: .mock)
    }
    var delegated: Gym?
    model.onSaved = { delegated = $0 }

    model.toggle(Gym.mock.equipment[0].id)
    await model.saveButtonTapped()

    #expect(saved.value?.equipment[0].isAvailable == !Gym.mock.equipment[0].isAvailable)
    expectNoDifference(delegated, saved.value)
    #expect(model.destination == nil)
  }

  @Test func saveFailureShowsAlertAndKeepsState() async {
    struct Failure: Error {}
    let model = withDependencies {
      $0.gymClient.save = { _ in throw Failure() }
    } operation: {
      EquipmentChecklistModel(gym: .mock)
    }
    model.onSaved = { _ in Issue.record("Should not delegate on failure") }

    await model.saveButtonTapped()

    #expect(model.destination.is(\.alert))
    #expect(model.isSaving == false)
  }
}
```

`Destination` is not `Equatable` here because it holds models; use case-path checks (`.is(\.alert)`)
or extract with `model.destination?.alert`.
