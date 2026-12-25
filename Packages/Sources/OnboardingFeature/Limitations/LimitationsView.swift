import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct LimitationsView: View {
  @Bindable var model: LimitationsModel
  private let mode: StepMode

  public init(model: LimitationsModel, mode: StepMode = .onboarding) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(
      title: "Anything we should work around?",
      subtitle: "We'll avoid or scale movements that load these areas."
    ) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
        DSSectionLabel("Areas")
        DSFlowLayout {
          ForEach(BodyArea.allCases, id: \.self) { area in
            DSChip(area.title, isSelected: model.limitations.areas.contains(area)) {
              model.areaTapped(area)
            }
          }
          DSChip("None", isSelected: model.limitations.hasNone) {
            model.noneTapped()
          }
        }
      }

      if model.limitations.areas.contains(.shoulder) {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
          DSSectionLabel("Shoulder: what to avoid")
          DSFlowLayout {
            DSChip("Any shoulder load", isSelected: !model.limitations.shoulderOverheadOnly) {
              model.shoulderLimitTapped(overheadOnly: false)
            }
            DSChip("Only overhead", isSelected: model.limitations.shoulderOverheadOnly) {
              model.shoulderLimitTapped(overheadOnly: true)
            }
          }
          Text(
            model.limitations.shoulderOverheadOnly
              ? "No overhead presses, no hanging. Floor press, rowing, SkiErg, slams and sled pulls stay."
              : "No presses, no hanging, no SkiErg, slams or sled pulls."
          )
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
        }
      }

      DSTextField(
        "Notes (optional)",
        text: $model.limitations.notes,
        placeholder: "e.g. Old disc issue, no heavy deadlifts from the floor",
        minHeight: 88
      )

      Label {
        Text("Rondello is not a medical device. If you have pain or a medical condition, check with a professional before training.")
      } icon: {
        Image(systemName: "exclamationmark.triangle")
      }
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
    } footer: {
      StepSubmitButton(mode: mode) { await model.continueButtonTapped() }
        .disabled(!model.canContinue)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

extension BodyArea {
  var title: LocalizedStringKey {
    switch self {
    case .shoulder: "Shoulder"
    case .elbow: "Elbow"
    case .wrist: "Wrist"
    case .lowerBack: "Lower back"
    case .hip: "Hip"
    case .knee: "Knee"
    case .ankle: "Ankle"
    }
  }
}

#Preview {
  LimitationsView(model: LimitationsModel(profile: .empty))
}

#Preview("Shoulder") {
  LimitationsView(
    model: LimitationsModel(
      profile: TrainingProfile(limitations: Limitations(areas: [.shoulder], shoulderOverheadOnly: true))
    )
  )
}
