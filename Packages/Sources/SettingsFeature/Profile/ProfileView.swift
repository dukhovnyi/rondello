import AppIconClient
import DesignSystem
import Models
import SwiftUI

/// Figma `21 Profile & settings`. The Subscription, Data and About sections come with
/// the features behind them. Return mode is a row, not a switch: turning it on needs a break length.
public struct ProfileView: View {
  let model: ProfileModel

  public init(model: ProfileModel) {
    self.model = model
  }

  public var body: some View {
    ScrollView {
      content
        .padding(.horizontal, CGFloat.ds.spacing.margin)
        .padding(.vertical, CGFloat.ds.spacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Color.ds.bg.canvas)
    .navigationTitle("Profile")
    .navigationBarTitleDisplayMode(.inline)
    .task { await model.task() }
  }

  @ViewBuilder private var content: some View {
    switch model.state {
    case .loading:
      ProgressView()
        .frame(maxWidth: .infinity)
    case let .loaded(user, training):
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.step) {
        header(user)
        DSSectionLabel("Training")
        trainingCard(training)
        DSSectionLabel("App icon")
        appIcons
      }
    case .failed:
      VStack(spacing: CGFloat.ds.spacing.l) {
        DSBanner(
          "Couldn't load your profile",
          message: "Your data is safe. Please try again.",
          kind: .warning,
          systemImage: "exclamationmark.triangle"
        )
        DSButton("Try again") { Task { await model.retryButtonTapped() } }
      }
    }
  }

  private func header(_ user: UserProfile) -> some View {
    HStack(spacing: 14) {
      DSAvatar(name: user.displayName)
      VStack(alignment: .leading, spacing: 2) {
        Group {
          if let name = user.displayName {
            Text(verbatim: name)
          } else {
            Text("Athlete")
          }
        }
        .dsTextStyle(.display4)
        .foregroundStyle(Color.ds.text.primary)
        Text("Training since \(user.createdAt, format: .dateTime.month(.abbreviated).year())")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
      }
    }
    .accessibilityElement(children: .combine)
  }

  private var appIcons: some View {
    VStack(spacing: CGFloat.ds.spacing.s) {
      DSOptionCard("Light", detail: "Red ring on a light tile", isSelected: model.appIcon == .light, swatchSize: 48) {
        DSAppIcon(.light, size: 48)
      } action: {
        Task { await model.appIconTapped(.light) }
      }
      DSOptionCard("Dark", detail: "Red ring on a dark tile", isSelected: model.appIcon == .dark, swatchSize: 48) {
        DSAppIcon(.dark, size: 48)
      } action: {
        Task { await model.appIconTapped(.dark) }
      }
      if model.appIconChangeFailed {
        DSBanner("Couldn't change the icon", message: "Please try again.", kind: .warning)
      }
    }
  }

  private func trainingCard(_ training: TrainingProfile) -> some View {
    DSCard(padding: 0) {
      VStack(spacing: 0) {
        DSListRow("Goal", value: training.goalSummary, showsDivider: false) { model.rowTapped(.goal) }
        DSListRow("Schedule", value: training.scheduleSummary) { model.rowTapped(.schedule) }
        DSListRow("Return mode", value: training.returnModeSummary) { model.rowTapped(.returnMode) }
        DSListRow("Limitations", value: training.limitationsSummary) { model.rowTapped(.limitations) }
      }
    }
  }
}

#Preview {
  NavigationStack {
    ProfileView(model: ProfileModel())
  }
}
