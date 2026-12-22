import DesignSystem
import Models
import SwiftUI
import SwiftUINavigation

public struct ScheduleView: View {
  @Bindable var model: ScheduleModel
  private let mode: StepMode

  public init(model: ScheduleModel, mode: StepMode = .onboarding) {
    self.model = model
    self.mode = mode
  }

  public var body: some View {
    DSStepScreen(title: "How much time do you have?", subtitle: nil) {
      group("Days per week") {
        ForEach(TrainingSchedule.daysPerWeekOptions, id: \.self) { days in
          DSChip("\(days)", isSelected: model.schedule.daysPerWeek == days) {
            model.daysPerWeekTapped(days)
          }
          .accessibilityLabel(Text("\(days) days per week"))
        }
      }

      group("Session length") {
        ForEach(TrainingSchedule.sessionMinutesOptions, id: \.self) { minutes in
          DSChip("\(minutes) min", isSelected: model.schedule.sessionMinutes == minutes) {
            model.sessionLengthTapped(minutes)
          }
        }
      }

      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
        DSSectionLabel("Preferred days")
        HStack(spacing: 0) {
          ForEach(Weekday.allCases, id: \.self) { day in
            DSDayChip(day.initial, isSelected: model.schedule.preferredDays.contains(day)) {
              model.dayTapped(day)
            }
            .accessibilityLabel(Text(day.name))
            if day != Weekday.allCases.last {
              Spacer(minLength: 0)
            }
          }
        }
      }

      summary
    } footer: {
      StepSubmitButton(mode: mode) { await model.continueButtonTapped() }
        .disabled(!model.canContinue)
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }

  private func group<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
      DSSectionLabel(title)
      DSFlowLayout { content() }
    }
  }

  private var summary: some View {
    DSCard {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
          Text(verbatim: "\(model.schedule.daysPerWeek) × \(model.schedule.sessionMinutes)")
            .font(.ds.metric(size: 40))
            .foregroundStyle(Color.ds.text.primary)
          Text("min / week")
            .dsTextStyle(.bodyM)
            .foregroundStyle(Color.ds.text.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
          Text("\(model.schedule.daysPerWeek) sessions of \(model.schedule.sessionMinutes) minutes a week")
        )
        Group {
          if model.hasDayMismatch {
            Text("Pick \(model.schedule.daysPerWeek) days, or none to train any day.")
              .foregroundStyle(Color.ds.state.danger)
          } else {
            Text(daysSummary + " We keep at least one rest day between hard sessions.")
              .foregroundStyle(Color.ds.text.secondary)
          }
        }
        .dsTextStyle(.bodyS)
      }
    }
  }

  private var daysSummary: String {
    let days = model.schedule.preferredDays.sorted()
    guard !days.isEmpty else { return String(localized: "Any days.") }
    return days.map(\.shortName).joined(separator: " · ") + "."
  }
}

extension Weekday {
  var initial: LocalizedStringKey {
    switch self {
    case .monday: "M"
    case .tuesday: "T"
    case .wednesday: "W"
    case .thursday: "T"
    case .friday: "F"
    case .saturday: "S"
    case .sunday: "S"
    }
  }

  var shortName: String {
    switch self {
    case .monday: String(localized: "Mon")
    case .tuesday: String(localized: "Tue")
    case .wednesday: String(localized: "Wed")
    case .thursday: String(localized: "Thu")
    case .friday: String(localized: "Fri")
    case .saturday: String(localized: "Sat")
    case .sunday: String(localized: "Sun")
    }
  }

  var name: String {
    switch self {
    case .monday: String(localized: "Monday")
    case .tuesday: String(localized: "Tuesday")
    case .wednesday: String(localized: "Wednesday")
    case .thursday: String(localized: "Thursday")
    case .friday: String(localized: "Friday")
    case .saturday: String(localized: "Saturday")
    case .sunday: String(localized: "Sunday")
    }
  }
}

#Preview {
  ScheduleView(model: ScheduleModel(profile: .empty))
}
