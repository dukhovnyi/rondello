import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct StartingPointView: View {
  @Bindable var model: StartingPointModel
  private let mode: StepMode

  public init(model: StartingPointModel, mode: StepMode = .onboarding) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(title: "Where are you starting from?", subtitle: nil) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
        DSSectionLabel("Experience")
        DSFlowLayout {
          ForEach(ExperienceLevel.allCases, id: \.self) { level in
            DSChip(level.title, isSelected: model.experience == level) {
              model.experienceTapped(level)
            }
          }
        }
      }

      DSCard {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          Toggle(
            "Coming back after a break",
            isOn: Binding(get: { model.isReturning }, set: { model.returningToggled($0) })
          )
          .toggleStyle(.dsSwitch)
          Text("We'll start lighter and use simple tests instead of asking for your 1RM.")
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
        }
      }

      if model.isReturning {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
          DSSectionLabel("How long was the break?")
          DSFlowLayout {
            ForEach(BreakLength.allCases, id: \.self) { length in
              DSChip(length.title, isSelected: model.breakLength == length) {
                model.breakLengthTapped(length)
              }
            }
          }
          DSBanner(
            message: "Return mode: loads start ~30% below your test results and grow by at most 5% a week.",
            kind: .info
          )
        }
      }
    } footer: {
      StepSubmitButton(mode: mode) { await model.continueButtonTapped() }
        .disabled(!model.canContinue)
    }
    .animation(.default, value: model.isReturning)
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

extension ExperienceLevel {
  var title: LocalizedStringKey {
    switch self {
    case .new: "New to this"
    case .some: "Some experience"
    case .experienced: "Experienced"
    }
  }
}

extension BreakLength {
  var title: LocalizedStringKey {
    switch self {
    case .underSixMonths: "Under 6 months"
    case .sixToTwentyFourMonths: "6–24 months"
    case .overTwoYears: "2+ years"
    }
  }
}

#Preview {
  StartingPointView(model: StartingPointModel(profile: .empty))
}
