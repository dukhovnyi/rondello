import DesignSystem
import SwiftUI
import SwiftUINavigation

public struct BaselineTestsView: View {
  @Bindable var model: BaselineTestsModel

  public init(model: BaselineTestsModel) {
    self.model = model
  }

  public var body: some View {
    DSStepScreen(
      title: "Let's find your starting point",
      subtitle: "Three easy tests instead of a 1RM. Enter recent numbers, or test in your first session."
    ) {
      VStack(spacing: CGFloat.ds.spacing.m) {
        TestCard(
          number: 1,
          title: "Goblet squat",
          detail: "10 smooth reps at a weight that feels 6/10",
          unit: "kg",
          placeholder: "16",
          text: $model.gobletSquatText,
          isInvalid: model.isGobletSquatInvalid,
          keyboard: .decimalPad
        )
        TestCard(
          number: 2,
          title: "Row 500 m",
          detail: "Steady pace, you could still talk",
          unit: "min",
          placeholder: "2:05",
          text: $model.rowText,
          isInvalid: model.isRowInvalid,
          keyboard: .numbersAndPunctuation
        )
        TestCard(
          number: 3,
          title: "Push-ups",
          detail: "Max reps with good form",
          unit: "reps",
          placeholder: "18",
          text: $model.pushUpsText,
          isInvalid: model.isPushUpsInvalid,
          keyboard: .numberPad
        )
      }

      if model.isReturnMode {
        DSBanner(
          "Return mode is on",
          message: "Your first loads will be ~30% below these estimates.",
          kind: .info
        )
      }
    } footer: {
      DSButton("Build my first week") { Task { await model.buildButtonTapped() } }
        .disabled(!model.canBuild)
      DSButton("Test in my first session instead", variant: .ghost, trailingSystemImage: nil) {
        Task { await model.testInFirstSessionButtonTapped() }
      }
    }
    .alert($model.alert) { action in await model.alertButtonTapped(action) }
  }
}

private struct TestCard: View {
  let number: Int
  let title: LocalizedStringKey
  let detail: LocalizedStringKey
  let unit: LocalizedStringKey
  let placeholder: String
  @Binding var text: String
  let isInvalid: Bool
  let keyboard: UIKeyboardType

  var body: some View {
    DSCard {
      HStack(spacing: CGFloat.ds.spacing.m) {
        Text(verbatim: "\(number)")
          .dsTextStyle(.bodyMSemibold)
          .foregroundStyle(Color.ds.text.inverse)
          .frame(width: 24, height: 24)
          .background(RoundedRectangle(cornerRadius: CGFloat.ds.radius.button).fill(Color.ds.bg.inverse))
          .accessibilityHidden(true)
        VStack(alignment: .leading, spacing: 2) {
          Text(title)
            .dsTextStyle(.bodyMSemibold)
            .foregroundStyle(Color.ds.text.primary)
          Text(detail)
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        VStack(spacing: 0) {
          TextField(text: $text, prompt: Text(verbatim: placeholder)) { Text(title) }
            .font(.ds.metric(size: 22))
            .multilineTextAlignment(.center)
            .keyboardType(keyboard)
            .foregroundStyle(isInvalid ? Color.ds.state.danger : Color.ds.text.primary)
          Text(unit)
            .dsLabelStyle()
            .foregroundStyle(Color.ds.text.secondary)
        }
        .frame(width: 72)
        .padding(.vertical, CGFloat.ds.spacing.s)
        .background(
          RoundedRectangle(cornerRadius: CGFloat.ds.radius.field, style: .continuous)
            .fill(Color.ds.bg.sunken)
        )
        .overlay {
          if isInvalid {
            RoundedRectangle(cornerRadius: CGFloat.ds.radius.field, style: .continuous)
              .strokeBorder(Color.ds.field.borderError, lineWidth: CGFloat.ds.border.focus)
          }
        }
        .accessibilityValue(isInvalid ? Text("Check this number") : Text(""))
      }
    }
  }
}

#Preview {
  BaselineTestsView(model: BaselineTestsModel(profile: .empty))
}
