import DesignSystem
import GymClient
import Models
import SwiftUI
import SwiftUINavigation

/// Figma `11e`, `11f`, `11g`, `11l`.
struct CheckInView: View {
  @Bindable var model: CheckInModel

  var body: some View {
    Group {
      switch model.step {
      case .trainAgain: TrainAgainView(model: model)
      case .feeling: feeling
      case .details: CheckInDetailsView(model: model)
      case let .rest(reason): CheckInRestView(model: model, reason: reason)
      }
    }
    // The warning is short; the questions need the whole sheet.
    .presentationDetents(model.step == .trainAgain ? [.medium, .large] : [.large])
    .presentationDragIndicator(.visible)
    .interactiveDismissDisabled(model.isStarting)
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var feeling: some View {
    DSStepScreen(
      title: "How do you feel today?",
      subtitle: subtitle,
      titleStyle: .display3
    ) {
      option("Good", detail: goodDetail, systemImage: "sun.max", feeling: .good)
      option("Okay", detail: "Something is a bit off", systemImage: "cloud.sun", feeling: .okay)
      option("Not great", detail: model.session == .workout ? "Let's make it easier" : "Several things are off", systemImage: "cloud", feeling: .notGreat)
      if model.isStarting { ProgressView().frame(maxWidth: .infinity) }
    } footer: {
      EmptyView()
    }
    .disabled(model.isStarting)
  }

  private var subtitle: LocalizedStringKey {
    switch model.session {
    case .workout: "We'll build today's workout around your answer."
    case .easyWorkout: "We'll build a short and easy workout around your answer."
    case .walk: "A quick check before your walk."
    }
  }

  private var goodDetail: LocalizedStringKey {
    switch model.session {
    case .workout: "Train as planned"
    case .easyWorkout: "Keep it short and easy"
    case .walk: "Go for an easy walk"
    }
  }

  private func option(
    _ title: LocalizedStringKey,
    detail: LocalizedStringKey,
    systemImage: String,
    feeling: Feeling
  ) -> some View {
    Button {
      Task { await model.feelingTapped(feeling) }
    } label: {
      DSCard {
        HStack(spacing: CGFloat.ds.spacing.l) {
          Image(systemName: systemImage)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(Color.ds.text.primary)
            .frame(width: 28, height: 28)
            .accessibilityHidden(true)
          VStack(alignment: .leading, spacing: 2) {
            Text(title)
              .dsTextStyle(.bodyMSemibold)
              .foregroundStyle(Color.ds.text.primary)
            Text(detail)
              .dsTextStyle(.bodyS)
              .foregroundStyle(Color.ds.text.secondary)
          }
          Spacer(minLength: 0)
          Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.ds.text.tertiary)
            .accessibilityHidden(true)
        }
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
  }
}

#Preview {
  CheckInView(model: CheckInModel(gymID: Gym.preview.id))
}
