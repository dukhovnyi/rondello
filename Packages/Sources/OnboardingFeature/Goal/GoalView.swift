import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct GoalView: View {
  @Bindable var model: GoalModel
  private let mode: StepMode

  public init(model: GoalModel, mode: StepMode = .onboarding) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(
      title: "What are you training for?",
      subtitle: "This shapes your weekly mix. You can change it anytime.",
      spacing: CGFloat.ds.spacing.m
    ) {
      VStack(spacing: CGFloat.ds.spacing.m) {
        ForEach(TrainingGoal.allCases, id: \.self) { goal in
          DSOptionCard(
            goal.title,
            detail: goal.detail,
            isSelected: model.selected == goal,
            swatch: { GoalSwatch(goal: goal) },
            action: { model.goalTapped(goal) }
          )
        }
      }
      .padding(.top, CGFloat.ds.spacing.s)
    } footer: {
      StepSubmitButton(mode: mode) { await model.continueButtonTapped() }
        .disabled(!model.canContinue)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

private struct GoalSwatch: View {
  let goal: TrainingGoal

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous)
    switch goal {
    case .functionalFitness:
      shape.fill(Color.ds.category.metcon)
    case .fitnessRacing:
      shape.fill(Color.ds.category.engine)
    case .hybrid:
      shape.fill(Color.ds.category.engine)
        .overlay { DSCategoryGlyph(.strength, size: 28) }
    }
  }
}

extension TrainingGoal {
  var title: LocalizedStringKey {
    switch self {
    case .functionalFitness: "Functional fitness"
    case .fitnessRacing: "Fitness racing"
    case .hybrid: "Hybrid"
    }
  }

  var detail: LocalizedStringKey {
    switch self {
    case .functionalFitness: "WODs, gymnastics and barbell work"
    case .fitnessRacing: "Running plus the 8 race stations"
    case .hybrid: "A balanced mix of both. Recommended"
    }
  }
}

#Preview {
  GoalView(model: GoalModel(profile: .empty))
}
