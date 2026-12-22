import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct LimitationsView: View {
  @Bindable var model: LimitationsModel

  public init(model: LimitationsModel) {
    self.model = model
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

      DSTextField(
        "Notes (optional)",
        text: $model.limitations.notes,
        placeholder: "e.g. Old disc issue, no heavy deadlifts from the floor",
        minHeight: 88
      )

      Label {
        Text("RONDA is not a medical device. If you have pain or a medical condition, check with a professional before training.")
      } icon: {
        Image(systemName: "exclamationmark.triangle")
      }
      .dsTextStyle(.bodyS)
      .foregroundStyle(Color.ds.text.secondary)
    } footer: {
      DSButton("Continue") { Task { await model.continueButtonTapped() } }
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
