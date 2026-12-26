import DesignSystem
import GymClient
import Models
import SwiftUI

/// Figma `11f What's off?`.
struct CheckInDetailsView: View {
  let model: CheckInModel

  var body: some View {
    DSStepScreen(
      title: "What's off?",
      subtitle: model.session == .workout ? "Pick all that apply. Only today's workout changes." : "Pick all that apply.",
      titleStyle: .display3
    ) {
      DSSectionLabel("In general")
      DSFlowLayout {
        ForEach(Symptom.allCases, id: \.self) { symptom in
          DSChip(symptom.title, isSelected: model.checkIn.symptoms.contains(symptom)) {
            model.symptomTapped(symptom)
          }
        }
      }
      DSSectionLabel("Pain in")
      DSFlowLayout {
        ForEach(BodyArea.allCases, id: \.self) { area in
          DSChip(area.title, isSelected: model.checkIn.pain.contains(area)) {
            model.painTapped(area)
          }
        }
      }
      DSSectionLabel("Warning signs")
      DSFlowLayout {
        ForEach(WarningSign.allCases, id: \.self) { sign in
          DSChip(sign.title, isSelected: model.checkIn.warningSigns.contains(sign)) {
            model.warningSignTapped(sign)
          }
        }
      }
      DSBanner("What changes today", message: change)
    } footer: {
      DSButton(continueTitle) { Task { await model.buildButtonTapped() } }
        .disabled(model.isStarting)
      DSButton("Back", variant: .ghost, trailingSystemImage: nil) { model.backButtonTapped() }
        .disabled(model.isStarting)
    }
  }

  private var continueTitle: LocalizedStringKey {
    if model.checkIn.restReason != nil { return "Continue" }
    return model.session == .walk ? "Start the walk" : "Build my workout"
  }

  private var change: LocalizedStringKey {
    if let reason = model.checkIn.restReason {
      return reason == .headache ? "No workout today: rest or an easy walk." : "No workout today."
    }
    switch model.session {
    case .workout:
      break
    case .easyWorkout:
      return model.checkIn.pain.isEmpty
        ? "The second workout stays short and easy."
        : "A short and easy workout, without exercises that load what hurts."
    case .walk:
      return "An easy walk. Stop if you feel worse."
    }
    let volume: LocalizedStringKey = model.checkIn.feeling == .notGreat
      ? "A short and easy workout instead of the planned one. It doesn't replace your next workout."
      : "The same workout with less volume and effort."
    let withPain: LocalizedStringKey = model.checkIn.feeling == .notGreat
      ? "A short and easy workout, without exercises that load what hurts."
      : "Less volume and effort, without exercises that load what hurts."
    return model.checkIn.pain.isEmpty ? volume : withPain
  }
}

private extension Symptom {
  var title: LocalizedStringKey {
    switch self {
    case .tired: "Tired"
    case .sore: "Sore muscles"
    case .headache: "Headache"
    }
  }
}

private extension WarningSign {
  var title: LocalizedStringKey {
    switch self {
    case .chestPain: "Chest pain"
    case .dizziness: "Dizziness"
    case .fever: "Fever"
    }
  }
}

private extension BodyArea {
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
  CheckInDetailsView(model: CheckInModel(gymID: Gym.preview.id))
}
