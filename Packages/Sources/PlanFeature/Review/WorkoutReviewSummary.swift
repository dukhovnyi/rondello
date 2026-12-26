import DesignSystem
import Models
import SwiftUI

/// Figma `Workout Review Summary`: the answer and the note after Done. Edit opens the card again.
struct WorkoutReviewSummary: View {
  let review: WorkoutReview
  let onEdit: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xs) {
      HStack(spacing: CGFloat.ds.spacing.s) {
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.ds.spacing.s) {
          Image(systemName: systemImage)
            .font(.system(.callout, weight: .medium))
            .accessibilityHidden(true)
          Text(title)
            .dsTextStyle(.bodyLSemibold)
        }
        .foregroundStyle(Color.ds.text.primary)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        Spacer(minLength: 0)
        DSButton("Edit", variant: .ghost, size: .small, trailingSystemImage: nil, action: onEdit)
          // The label lines up with the text below; the tap area reaches the edge of the card.
          .padding(.trailing, -14)
          .accessibilityHint(Text("Changes your answer or note"))
      }
      // The button brings its own space above and below.
      .padding(.vertical, -CGFloat.ds.spacing.s)
      if review.hasNote {
        Text(verbatim: review.note.trimmingCharacters(in: .whitespacesAndNewlines))
          .dsTextStyle(.bodyM)
          .foregroundStyle(Color.ds.text.primary)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .multilineTextAlignment(.leading)
  }

  private var title: LocalizedStringKey {
    switch review.liked {
    case true: "You liked it"
    case false: "You didn't like it"
    case nil: "Your note"
    }
  }

  private var systemImage: String {
    switch review.liked {
    case true: "hand.thumbsup"
    case false: "hand.thumbsdown"
    case nil: "doc.text"
    }
  }
}

#Preview {
  VStack {
    DSCard { WorkoutReviewSummary(review: WorkoutReview(liked: true, note: "Squat felt light."), onEdit: {}) }
    DSCard { WorkoutReviewSummary(review: WorkoutReview(liked: false), onEdit: {}) }
    DSCard { WorkoutReviewSummary(review: WorkoutReview(note: "Squat felt light."), onEdit: {}) }
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
