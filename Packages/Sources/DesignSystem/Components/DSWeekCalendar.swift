import SwiftUI

/// Figma `12 Week plan` calendar: one week of days with a dot for what is on each. Swipe for other weeks.
public struct DSWeekCalendar: View {
  public enum Marker: String, CaseIterable, Sendable {
    case rest, done, planned
  }

  public struct Day: Identifiable, Hashable, Sendable {
    public let id: Date
    let initial: String
    let number: String
    let marker: Marker
    let isToday: Bool
    let accessibilityLabel: String

    /// - Parameter accessibilityLabel: The full date and what is on it: the dot says nothing to VoiceOver.
    public init(
      id: Date, initial: String, number: String, marker: Marker, isToday: Bool = false, accessibilityLabel: String
    ) {
      self.id = id
      self.initial = initial
      self.number = number
      self.marker = marker
      self.isToday = isToday
      self.accessibilityLabel = accessibilityLabel
    }
  }

  public struct Week: Identifiable, Hashable, Sendable {
    /// First day.
    public let id: Date
    let days: [Day]

    public init(id: Date, days: [Day]) {
      self.id = id
      self.days = days
    }
  }

  private let weeks: [Week]
  private let selection: Day.ID?
  @Binding private var visibleWeek: Week.ID?
  private let action: (Day.ID) -> Void

  public init(
    weeks: [Week],
    selection: Day.ID?,
    visibleWeek: Binding<Week.ID?>,
    action: @escaping (Day.ID) -> Void
  ) {
    self.weeks = weeks
    self.selection = selection
    self._visibleWeek = visibleWeek
    self.action = action
  }

  public var body: some View {
    ScrollView(.horizontal) {
      LazyHStack(spacing: 0) {
        ForEach(weeks) { week in
          HStack(spacing: 0) {
            ForEach(week.days) { day in
              DSWeekCalendarDay(day: day, isSelected: day.id == selection) { action(day.id) }
                .frame(maxWidth: .infinity)
            }
          }
          .containerRelativeFrame(.horizontal)
        }
      }
      .scrollTargetLayout()
    }
    .scrollTargetBehavior(.paging)
    .scrollPosition(id: $visibleWeek)
    .scrollIndicators(.hidden)
    .fixedSize(horizontal: false, vertical: true)
    // Seven columns: larger text would not fit, and VoiceOver reads the full date.
    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
  }
}

private struct DSWeekCalendarDay: View {
  let day: DSWeekCalendar.Day
  let isSelected: Bool
  let action: () -> Void

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: CGFloat.ds.radius.card, style: .continuous)
    Button(action: action) {
      VStack(spacing: 6) {
        Text(verbatim: day.initial)
          .dsLabelStyle()
          .foregroundStyle(isSelected ? Color.ds.text.tertiary : Color.ds.text.secondary)
        Text(verbatim: day.number)
          .font(.ds.metric(size: 18))
          .minimumScaleFactor(0.7)
          .lineLimit(1)
          .foregroundStyle(isSelected ? Color.ds.text.inverse : Color.ds.text.primary)
        Circle()
          .fill(dot)
          .frame(width: 6, height: 6)
      }
      .padding(.vertical, 10)
      .frame(width: 44)
      .background { if isSelected { shape.fill(Color.ds.bg.inverse) } }
      .overlay {
        if day.isToday, !isSelected {
          shape.strokeBorder(Color.ds.border.strong, lineWidth: CGFloat.ds.border.hairline)
        }
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(verbatim: day.accessibilityLabel))
    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
  }

  private var dot: DSColorToken {
    switch day.marker {
    case .rest: Color.ds.border.default
    case .done: Color.ds.state.success
    case .planned: Color.ds.brand.primary
    }
  }
}

#Preview("Week calendar") {
  @Previewable @State var selection: Date? = Date(timeIntervalSinceReferenceDate: 0)
  @Previewable @State var week: Date? = Date(timeIntervalSinceReferenceDate: 0)
  let days = (0..<7).map { index in
    DSWeekCalendar.Day(
      id: Date(timeIntervalSinceReferenceDate: Double(index) * 86_400),
      initial: ["M", "T", "W", "T", "F", "S", "S"][index],
      number: "\(index + 1)",
      marker: DSWeekCalendar.Marker.allCases[index % 3],
      isToday: index == 1,
      accessibilityLabel: "Day \(index + 1)"
    )
  }
  DSWeekCalendar(
    weeks: [DSWeekCalendar.Week(id: days[0].id, days: days)], selection: selection, visibleWeek: $week
  ) { selection = $0 }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
