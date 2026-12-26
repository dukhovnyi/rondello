import DesignSystem
import Models
import PlanClient
import SwiftUI

/// Figma `Session Row / Current`: what opens under the row of the part to do now.
struct CurrentPartDetails: View {
  let part: WorkoutPart
  let onDetails: () -> Void
  let onDone: () -> Void
  let onSkip: () -> Void

  /// The width of the row's circle, so the exercises line up with the name above.
  private let leadingInset: CGFloat = 52

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.m) {
      Button(action: onDetails) {
        VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
          info
          WorkoutPartDetails(part: part, showsInstructions: false, showsNotes: true)
        }
        .padding(.leading, leadingInset)
        .padding(.trailing, CGFloat.ds.spacing.l)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityElement(children: .combine)
      .accessibilityHint(Text("Shows how to do each exercise"))
      HStack(spacing: CGFloat.ds.spacing.xs) {
        DSButton("Block done", trailingSystemImage: "checkmark", action: onDone)
        DSButton("Skip", variant: .ghost, trailingSystemImage: nil, action: onSkip)
          .fixedSize(horizontal: true, vertical: false)
      }
      .padding(.horizontal, CGFloat.ds.spacing.l)
    }
    .padding(.bottom, CGFloat.ds.spacing.l)
  }

  /// In one line when it fits; otherwise (long text, large type) the instructions go below.
  private var info: some View {
    ViewThatFits(in: .horizontal) {
      HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
        now
        instructions
        Spacer(minLength: 0)
        tag
      }
      VStack(alignment: .leading, spacing: CGFloat.ds.spacing.s) {
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
          now
          Spacer(minLength: 0)
          tag
        }
        instructions
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }

  private var now: some View {
    Text("Now")
      .dsLabelStyle()
      .foregroundStyle(Color.ds.text.brand)
      // The row above already says it.
      .accessibilityHidden(true)
  }

  @ViewBuilder private var instructions: some View {
    if let instructions = part.instructions {
      Text(verbatim: instructions)
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.secondary)
        .multilineTextAlignment(.leading)
    }
  }

  @ViewBuilder private var tag: some View {
    if let category = part.category {
      DSTag("\(category.title)", kind: .category(category.designCategory))
    }
  }
}

#Preview {
  CurrentPartDetails(part: .block(WorkoutPlan.preview.blocks[1]), onDetails: {}, onDone: {}, onSkip: {})
}
