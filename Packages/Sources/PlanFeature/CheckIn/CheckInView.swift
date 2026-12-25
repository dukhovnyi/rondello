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
      case .feeling: feeling
      case .details: CheckInDetailsView(model: model)
      case let .rest(reason): CheckInRestView(model: model, reason: reason)
      }
    }
    .presentationDragIndicator(.visible)
    .interactiveDismissDisabled(model.isStarting)
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var feeling: some View {
    DSStepScreen(
      title: "How do you feel today?",
      subtitle: "We'll build today's workout around your answer.",
      titleStyle: .display3
    ) {
      option("Good", detail: "Train as planned", systemImage: "sun.max", feeling: .good)
      option("Okay", detail: "Something is a bit off", systemImage: "cloud.sun", feeling: .okay)
      option("Not great", detail: "Let's make it easier", systemImage: "cloud", feeling: .notGreat)
      if model.isStarting { ProgressView().frame(maxWidth: .infinity) }
    } footer: {
      EmptyView()
    }
    .disabled(model.isStarting)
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
