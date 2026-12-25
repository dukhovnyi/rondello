import DesignSystem
import Models
import PlanClient
import SwiftUI

/// "How was it?": liked or not, and a short note.
struct WorkoutReviewView: View {
  @Bindable var model: WorkoutReviewModel
  @Environment(\.scenePhase) private var scenePhase

  var body: some View {
    DSCard(cornerRadius: CGFloat.ds.radius.panel) {
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
        Text("How was it?")
          .dsTextStyle(.bodyLSemibold)
          .foregroundStyle(Color.ds.text.primary)
          .accessibilityAddTraits(.isHeader)
        HStack(spacing: CGFloat.ds.spacing.s) {
          DSChip("Liked it", isSelected: model.liked == true) { Task { await model.likedTapped(true) } }
          DSChip("Didn't like it", isSelected: model.liked == false) { Task { await model.likedTapped(false) } }
        }
        DSTextField("Note", text: $model.note, placeholder: "What to keep or change", minHeight: 88)
        switch model.status {
        case .unchanged:
          EmptyView()
        case .saved:
          Text("Saved")
            .dsTextStyle(.bodyS)
            .foregroundStyle(Color.ds.text.secondary)
        case .failed:
          DSBanner("Couldn't save", message: "Your text is still here.", kind: .warning)
          DSButton("Try again", variant: .outline, size: .small) { Task { await model.save() } }
        }
      }
    }
    .task(id: model.note) { await model.noteChanged() }
    .onDisappear { Task { await model.save() } }
    .onChange(of: scenePhase) {
      if scenePhase != .active { Task { await model.save() } }
    }
  }
}

#Preview {
  WorkoutReviewView(model: WorkoutReviewModel(workout: .preview)).padding()
}
