import DesignSystem
import SwiftUI

/// Header of Figma `11 Today` (date, title, profile button, gym switcher) and the state of the day:
/// no gym yet (`11b`), ready to start (`11d`), in progress (`11h.1`–`11h.3`, `11m.1`, `11r`) or done (`11p`, `11s`).
public struct TodayView: View {
  @Bindable var model: TodayModel
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isVisible = false
  @State private var isKeyboardShown = false
  @State private var reviewHeight: CGFloat = 0

  public init(model: TodayModel) {
    self.model = model
  }

  public var body: some View {
    ScrollViewReader { proxy in
      screen
        // The card grows with the note and after Edit: keep Done in sight, above the keyboard.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
          showReview(proxy)
        }
        .onChange(of: reviewHeight) {
          if isKeyboardShown || model.review?.showsDone == true { showReview(proxy) }
        }
        // Done appears with the first answer, maybe behind the pinned button.
        .onChange(of: model.review?.showsDone) {
          if model.review?.showsDone == true { showReview(proxy) }
        }
    }
    .onAppear { isVisible = true }
    .onDisappear { isVisible = false }
  }

  private func showReview(_ proxy: ScrollViewProxy) {
    guard isVisible, model.review?.isFolded == false else { return }
    withAnimation(reduceMotion ? nil : .snappy) {
      proxy.scrollTo(WorkoutReviewView.scrollID, anchor: .bottom)
    }
  }

  private var screen: some View {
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
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if case let .active(workout) = model.content {
        TodayFinishBar(
          workout: workout,
          canCancel: model.canCancelStart,
          onFinish: { model.finishWorkoutButtonTapped() },
          onCancelStart: { model.cancelStartButtonTapped() }
        )
      } else if model.canTrainAgain, !isKeyboardShown {
        // While the note is typed there is no room for the button.
        TodayBottomBar {
          DSButton("Train again", variant: .outline, trailingSystemImage: nil) { model.trainAgainButtonTapped() }
        }
      }
    }
    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
      isKeyboardShown = true
    }
    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
      isKeyboardShown = false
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
        isSecondToday: model.earlierSession != nil,
        progressSaveFailed: model.progressSaveFailed,
        onPart: { model.workoutPartTapped($0) },
        onToggleDone: { part in Task { await model.partDoneToggled(part) } },
        onSkip: { part in Task { await model.skipPartButtonTapped(part) } },
        onResumeSkipped: { part in Task { await model.skippedPartTapped(part) } },
        onRetrySave: { Task { await model.retrySavingProgressButtonTapped() } }
      )
      resetButton
    case let .done(workout):
      if let earlier = model.earlierSession {
        TodayTwoDoneView(
          sessions: [earlier, workout], review: model.review,
          onReviewResized: { reviewHeight = $0 }, onSession: { model.doneSessionTapped($0) }
        )
      } else {
        TodayDoneView(
          workout: workout, review: model.review,
          onReviewResized: { reviewHeight = $0 }, onPart: { model.workoutPartTapped($0) }
        )
      }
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
