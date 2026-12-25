import DesignSystem
import SwiftUI

/// Header of Figma `11 Today` (date, title, profile button, gym switcher) and the state of the day:
/// no gym yet (`11b`), ready to start (`11d`), in progress (`11h`, `11m`) or done (`11j`).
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
    // Starting and finishing show another day state: begin at its top, not where the list was left.
    .id(scrollIdentity)
    .background(Color.ds.bg.canvas)
    // Long workouts scroll: keep them from showing through the status bar.
    .safeAreaInset(edge: .top, spacing: 0) {
      Color.clear.frame(height: 0).background(Color.ds.bg.canvas)
    }
    .task(id: scenePhase) {
      guard scenePhase == .active else { return }
      await model.refresh()
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
    .sheet(item: $model.destination.checkIn) { CheckInView(model: $0) }
    .sheet(item: $model.destination.finish) { FinishWorkoutView(model: $0) }
    .sheet(item: $model.destination.part) { WorkoutPartView(model: $0) }
  }

  private var scrollIdentity: String {
    switch model.content {
    case .loading, .failed, .noGym, .ready: "before"
    case .active: "active"
    case .done: "done"
    }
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
      if model.showsGymSwitcher {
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
    case let .ready(session, previous):
      TodayReadyView(
        session: session,
        previous: previous,
        showsBaselineCard: model.latestWorkout == nil && model.trainingProfile.baseline == .notTested,
        onStart: { model.startWorkoutButtonTapped() },
        onBaselineTests: { model.baselineTestsButtonTapped() }
      )
    case let .active(workout):
      TodayActiveView(
        workout: workout,
        canCancel: model.canCancelStart,
        onPart: { model.workoutPartTapped($0) },
        onFinish: { model.finishWorkoutButtonTapped() },
        onCancelStart: { model.cancelStartButtonTapped() }
      )
      resetButton
    case let .done(workout):
      TodayDoneView(workout: workout, review: model.review, onPart: { model.workoutPartTapped($0) })
      resetButton
    }
  }

  /// Development builds only.
  @ViewBuilder private var resetButton: some View {
    #if DEBUG
      DSButton("Debug: reset today", variant: .outline, size: .small, trailingSystemImage: nil) {
        Task { await model.resetTodayButtonTapped() }
      }
      .padding(.top, CGFloat.ds.spacing.l)
    #endif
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
