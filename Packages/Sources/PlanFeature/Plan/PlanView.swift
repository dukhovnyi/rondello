import DesignSystem
import Models
import SwiftUI

/// Figma `12 Week plan`: header with the profile button, the calendar and the list of sessions.
/// A tap on a day scrolls the list to its session, or to the closest one.
public struct PlanView: View {
  @Bindable var model: PlanModel
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  public init(model: PlanModel) {
    self.model = model
  }

  public var body: some View {
    Group {
      if model.isLoaded {
        list
      } else {
        VStack {
          if model.loadFailed { failure }
        }
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
      }
    }
    .safeAreaInset(edge: .top, spacing: 0) { pinnedTop }
    .background(Color.ds.bg.canvas)
    .task(id: scenePhase) {
      guard scenePhase == .active else { return }
      await model.refresh()
    }
  }

  /// Stays while the list scrolls under it, up to the top of the screen: a tap on a day moves the list.
  private var pinnedTop: some View {
    VStack(alignment: .leading, spacing: 14) {
      header
      if model.isLoaded { calendar }
    }
    .padding(.horizontal, CGFloat.ds.spacing.margin)
    .padding(.top, CGFloat.ds.spacing.s)
    .padding(.bottom, 14)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background { DSEdgeFade(edge: .top).ignoresSafeArea(edges: .top) }
  }

  private var header: some View {
    HStack(alignment: .bottom, spacing: CGFloat.ds.spacing.m) {
      VStack(alignment: .leading, spacing: 2) {
        Group {
          if let week = model.visibleWeek {
            // The middle of the week decides the month.
            Text(week.days[3], format: .dateTime.month(.wide).year())
          } else {
            // Keeps the title in place until the date is known.
            Text(verbatim: " ")
          }
        }
        .dsLabelStyle()
        .foregroundStyle(Color.ds.text.secondary)
        Text(verbatim: model.visibleWeek.map(title) ?? String(localized: "This week"))
          .dsTextStyle(.display2)
          .foregroundStyle(Color.ds.text.primary)
          .lineLimit(1)
          .minimumScaleFactor(0.6)
          .accessibilityAddTraits(.isHeader)
      }
      Spacer(minLength: 0)
      DSIconButton(systemImage: "person", accessibilityLabel: "Profile", variant: .surface) {
        model.profileButtonTapped()
      }
    }
  }

  private var calendar: some View {
    DSWeekCalendar(
      weeks: model.weeks.map { DSWeekCalendar.Week(id: $0.id, days: $0.days.map(calendarDay)) },
      selection: model.selectedDay,
      visibleWeek: $model.visibleWeekID
    ) { model.dayTapped($0) }
  }

  private var list: some View {
    ScrollViewReader { proxy in
      ScrollView {
        LazyVStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          if model.loadFailed { failure }
          ForEach(model.weeks.filter { !$0.entries.isEmpty }) { week in
            Text(verbatim: title(of: week))
              .dsLabelStyle()
              .foregroundStyle(Color.ds.text.secondary)
              .accessibilityAddTraits(.isHeader)
              .padding(.top, CGFloat.ds.spacing.s)
            ForEach(week.entries) { entry in
              row(entry)
                .id(entry.id)
            }
          }
          if !model.hasChosenDays { chooseDays }
        }
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .padding(.bottom, CGFloat.ds.spacing.xl)
      }
      .task(id: model.scrollRequest) {
        guard let request = model.scrollRequest else { return }
        withAnimation(request.isAnimated && !reduceMotion ? .easeInOut : nil) {
          proxy.scrollTo(request.entryID, anchor: .top)
        }
      }
    }
  }

  @ViewBuilder private func row(_ entry: PlanEntry) -> some View {
    let card = PlanEntryCard(
      entry: entry,
      isToday: entry.day == model.today,
      isSelected: entry.id == model.selectedEntryID
    )
    if entry.canBeOpened {
      Button {
        model.entryTapped(entry)
      } label: {
        card.contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityHint(Text("Shows what was in the workout"))
    } else {
      card
    }
  }

  private var chooseDays: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      DSBanner(
        "Train on any days",
        message: "Choose your training days to see them in the calendar."
      )
      DSButton("Choose days", variant: .outline, size: .small, trailingSystemImage: nil) {
        model.chooseDaysButtonTapped()
      }
    }
    .padding(.top, CGFloat.ds.spacing.s)
  }

  private var failure: some View {
    VStack(spacing: CGFloat.ds.spacing.m) {
      DSBanner("Couldn't load your plan", message: "Nothing was lost. Please try again.", kind: .warning)
      DSButton("Try again", trailingSystemImage: "arrow.clockwise") {
        Task { await model.retryButtonTapped() }
      }
    }
  }

  private func title(of week: PlanWeek) -> String {
    switch week.offset {
    case 0: String(localized: "This week")
    case 1: String(localized: "Next week")
    case -1: String(localized: "Last week")
    default: (week.days[0]..<week.days[6]).formatted(.interval.day().month(.abbreviated))
    }
  }

  private func calendarDay(_ day: Date) -> DSWeekCalendar.Day {
    let entries = model.entries(on: day)
    let marker: DSWeekCalendar.Marker
    let state: String
    if entries.contains(where: { if case .started(_, isActive: false) = $0.content { true } else { false } }) {
      (marker, state) = (.done, String(localized: "done"))
    } else if entries.contains(where: { $0.content != .restAdvised }) {
      (marker, state) = (.planned, String(localized: "workout"))
    } else {
      (marker, state) = (.rest, String(localized: "rest"))
    }
    let date = day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    return DSWeekCalendar.Day(
      id: day,
      initial: day.formatted(.dateTime.weekday(.narrow)),
      number: day.formatted(.dateTime.day()),
      marker: marker,
      isToday: day == model.today,
      accessibilityLabel: "\(date), \(state)"
    )
  }
}

#Preview {
  PlanView(model: PlanModel())
}
