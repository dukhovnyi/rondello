import Models
import Testing

struct TrainingScheduleTests {
  @Test func defaultIsValidWithAnyDays() {
    let schedule = TrainingSchedule()
    #expect(schedule.isValid)
    #expect(schedule.preferredDays.isEmpty)
  }

  @Test(arguments: [
    (days: 4, preferred: [Weekday](), valid: true),
    (days: 4, preferred: [.monday, .tuesday, .thursday, .saturday], valid: true),
    (days: 4, preferred: [.monday, .tuesday], valid: false),
    (days: 2, preferred: [.monday, .tuesday, .friday], valid: false),
    (days: 1, preferred: [], valid: false),
    (days: 7, preferred: [], valid: false),
  ])
  func preferredDaysMustMatchDaysPerWeek(days: Int, preferred: [Weekday], valid: Bool) {
    let schedule = TrainingSchedule(daysPerWeek: days, sessionMinutes: 60, preferredDays: Set(preferred))
    #expect(schedule.isValid == valid)
  }

  @Test func unsupportedSessionLengthIsInvalid() {
    #expect(!TrainingSchedule(daysPerWeek: 3, sessionMinutes: 50).isValid)
  }

  @Test func toggleAddsThenRemovesDay() {
    var schedule = TrainingSchedule()
    schedule.toggle(.friday)
    #expect(schedule.preferredDays == [.friday])
    schedule.toggle(.friday)
    #expect(schedule.preferredDays.isEmpty)
  }

  @Test func weekdaysSortMondayFirst() {
    #expect([Weekday.sunday, .monday, .wednesday].sorted() == [.monday, .wednesday, .sunday])
  }

  @Test func minutesPerWeek() {
    #expect(TrainingSchedule(daysPerWeek: 4, sessionMinutes: 60).minutesPerWeek == 240)
  }
}
