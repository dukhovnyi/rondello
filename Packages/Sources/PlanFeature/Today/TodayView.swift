import DesignSystem
import SwiftUI

/// Header of Figma `11 Today` (date, title, profile button, gym switcher) and the first-run states
/// `11b` and `11c`. The session itself arrives with plan generation.
public struct TodayView: View {
  @Bindable var model: TodayModel
  @Environment(\.scenePhase) private var scenePhase

  public init(model: TodayModel) {
    self.model = model
  }

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        header
        content
      }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.top, CGFloat.ds.spacing.s)
      .padding(.bottom, CGFloat.ds.spacing.xl)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Color.ds.bg.canvas)
    .task(id: scenePhase) {
      guard scenePhase == .active else { return }
      await model.refresh()
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
      HStack(alignment: .bottom, spacing: CGFloat.ds.spacing.m) {
        VStack(alignment: .leading, spacing: 2) {
          dateLabel
          Text("Today")
            .dsTextStyle(.display2)
            .foregroundStyle(Color.ds.text.primary)
            .accessibilityAddTraits(.isHeader)
        }
        Spacer(minLength: 0)
        DSIconButton(systemImage: "person", accessibilityLabel: "Profile", variant: .surface) {
          model.profileButtonTapped()
        }
      }
      if model.isLoaded {
        gymSwitcher
      }
    }
  }

  @ViewBuilder private var content: some View {
    switch model.content {
    case .loading:
      EmptyView()
    case .failed:
      DSBanner("Couldn't load your day", message: "Nothing was lost. Please try again.", kind: .warning)
      DSButton("Try again", trailingSystemImage: "arrow.clockwise") {
        Task { await model.retryButtonTapped() }
      }
    case let .noGym(profile):
      TodayNoGymView(
        profile: profile,
        isSaving: model.isSaving,
        onAddGym: { model.addGymButtonTapped() },
        onWithoutGym: { Task { await model.withoutGymButtonTapped() } }
      )
    case let .noPlan(gym, profile):
      TodayNoPlanView(
        gym: gym,
        profile: profile,
        onBuildPlan: { model.buildPlanButtonTapped() },
        onBaselineTests: { model.baselineTestsButtonTapped() }
      )
    }
  }

  private var dateLabel: some View {
    Group {
      if let date = model.date {
        Text(date, format: .dateTime.weekday(.wide).day().month(.abbreviated))
      } else {
        // Keeps the title in place until the date is known.
        Text(verbatim: " ")
      }
    }
    .dsLabelStyle()
    .foregroundStyle(Color.ds.text.secondary)
  }

  @ViewBuilder private var gymSwitcher: some View {
    if let gym = model.gym {
      DSSwitcherPill("Training at", value: "\(gym.name)", systemImage: "mappin.circle") {
        model.gymButtonTapped()
      }
      .accessibilityHint(Text("Changes the gym"))
    } else {
      DSSwitcherPill(value: "Add a gym", systemImage: "mappin.circle", showsChevron: false) {
        model.gymButtonTapped()
      }
    }
  }
}

#Preview {
  TodayView(model: TodayModel())
}
