import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `Workout Review`: liked or not, and a short note. After Done it is folded into `WorkoutReviewSummary`.
struct WorkoutReviewView: View {
  /// Lets the screen keep the card above the keyboard.
  static let scrollID = "workoutReview"

  @Bindable var model: WorkoutReviewModel
  var title: LocalizedStringKey = "How was it?"
  /// The new height, e.g. when the note takes one more line.
  var onResized: (CGFloat) -> Void = { _ in }
  @Environment(\.scenePhase) private var scenePhase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    DSCard(cornerRadius: CGFloat.ds.radius.panel) {
      if model.isFolded {
        WorkoutReviewSummary(review: WorkoutReview(liked: model.liked, note: model.note)) {
          model.editButtonTapped()
        }
      } else {
        form
      }
    }
    .animation(reduceMotion ? nil : .snappy, value: model.isFolded)
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onResized($0) }
    .id(Self.scrollID)
    .task(id: model.note) { await model.noteChanged() }
    .onDisappear { Task { await model.save() } }
    .onChange(of: scenePhase) {
      if scenePhase != .active { Task { await model.save() } }
    }
  }

  private var form: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      Text(title)
        .dsTextStyle(.bodyLSemibold)
        .foregroundStyle(Color.ds.text.primary)
        .accessibilityAddTraits(.isHeader)
      HStack(spacing: CGFloat.ds.spacing.s) {
        DSChip("Liked it", isSelected: model.liked == true) { Task { await model.likedTapped(true) } }
        DSChip("Didn't like it", isSelected: model.liked == false) { Task { await model.likedTapped(false) } }
      }
      DSTextField("Note for yourself", text: $model.note, placeholder: "What to remember", minHeight: 88)
      HStack(spacing: CGFloat.ds.spacing.s) {
        Text("Shown only to you")
          .dsTextStyle(.bodyS)
          .foregroundStyle(Color.ds.text.secondary)
        Spacer(minLength: 0)
        if model.showsDone {
          DSButton("Done", variant: .outline, size: .small, trailingSystemImage: nil) {
            Task { await model.doneButtonTapped() }
          }
        }
      }
      // The card keeps its height when Done appears.
      .frame(minHeight: CGFloat.ds.size.hitTarget)
      if model.saveFailed {
        DSBanner("Couldn't save", message: "Your text is still here.", kind: .warning)
        DSButton("Try again", variant: .outline, size: .small) { Task { await model.save() } }
      }
    }
  }
}

#Preview {
  WorkoutReviewView(model: WorkoutReviewModel(workout: .preview)).padding()
}
