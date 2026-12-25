import DesignSystem
import SwiftUI

struct WeekCalendarPage: View {
  @State private var selection: Date? = Self.date(3)
  @State private var visibleWeek: Date? = Self.date(0)

  var body: some View {
    PlaybookSection("Weeks", note: "Swipe for the next week. The outline is today.") {
      DSWeekCalendar(weeks: Self.weeks, selection: selection, visibleWeek: $visibleWeek) { selection = $0 }
    }
  }

  private static let weeks: [DSWeekCalendar.Week] = (0..<3).map { week in
    DSWeekCalendar.Week(id: date(week * 7), days: (0..<7).map { day(week * 7 + $0) })
  }

  private static func date(_ index: Int) -> Date {
    Date(timeIntervalSinceReferenceDate: Double(index) * 86_400)
  }

  private static func day(_ index: Int) -> DSWeekCalendar.Day {
    let marker: DSWeekCalendar.Marker = index < 2 ? .done : (index.isMultiple(of: 2) ? .rest : .planned)
    return DSWeekCalendar.Day(
      id: date(index),
      initial: ["M", "T", "W", "T", "F", "S", "S"][index % 7],
      number: "\(index + 1)",
      marker: marker,
      isToday: index == 2,
      accessibilityLabel: "Day \(index + 1)"
    )
  }
}

#Preview {
  ScrollView { WeekCalendarPage().padding() }.background(Color.ds.bg.canvas)
}
