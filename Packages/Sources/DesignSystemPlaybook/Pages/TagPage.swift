import DesignSystem
import SwiftUI

struct TagPage: View {
  @State private var title = "Strength"
  @State private var kind: DSTag.Kind = .category(.strength)

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        DSTag(LocalizedStringKey(title), kind: kind)
      }
      PlaybookControls {
        PlaybookTextInput(title: "Title", text: $title)
        PlaybookPicker(title: "Kind", selection: $kind, options: DSTag.Kind.allCases) { $0.playbookTitle }
      }
      PlaybookSection("Kinds") {
        ForEach(DSTag.Kind.allCases, id: \.self) { kind in
          PlaybookState(kind.playbookTitle) {
            DSTag(LocalizedStringKey(kind.playbookTitle), kind: kind)
          }
        }
      }
      PlaybookSection("Edge cases") {
        PlaybookState("Truncated in 90 pt") {
          DSTag("Strength endurance", kind: .category(.strength)).frame(width: 90, alignment: .leading)
        }
        PlaybookState("In a row") {
          HStack(spacing: CGFloat.ds.spacing.s) {
            DSTag("Metcon", kind: .category(.metcon))
            DSTag("20 min", kind: .neutral)
            DSTag("Done", kind: .success)
          }
        }
      }
    }
  }
}

private extension DSTag.Kind {
  var playbookTitle: String {
    switch self {
    case .category(let category): category.rawValue.capitalized
    case .neutral: "Neutral"
    case .success: "Success"
    }
  }
}

#Preview {
  ScrollView { TagPage().padding() }.background(Color.ds.bg.canvas)
}
