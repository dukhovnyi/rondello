import DesignSystem
import SwiftUI

struct BannerPage: View {
  private static let icons = ["info.circle", "checkmark.circle", "exclamationmark.triangle", "sparkles", "bolt.heart"]

  @State private var kind: DSBanner.Kind = .info
  @State private var title = "Return mode is on"
  @State private var message = "Loads start ~30% below your tests and grow by at most 5% a week."
  @State private var showsMessage = true
  @State private var icon = "info.circle"

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Playground") {
        DSBanner(
          LocalizedStringKey(title),
          message: showsMessage ? LocalizedStringKey(message) : nil,
          kind: kind,
          systemImage: icon
        )
      }
      PlaybookControls {
        PlaybookPicker(title: "Kind", selection: $kind, options: DSBanner.Kind.allCases) { $0.rawValue }
        PlaybookPicker(title: "Icon", selection: $icon, options: Self.icons) { $0 }
        PlaybookTextInput(title: "Title", text: $title)
        Toggle(isOn: $showsMessage) { Text(verbatim: "Message") }
        PlaybookTextInput(title: "Message text", text: $message)
      }
      PlaybookSection("Kinds") {
        ForEach(DSBanner.Kind.allCases, id: \.self) { kind in
          PlaybookState(kind.rawValue) {
            DSBanner(
              "Return mode is on",
              message: "Loads start ~30% below your tests and grow by at most 5% a week.",
              kind: kind
            )
          }
        }
      }
      PlaybookSection("Edge cases") {
        PlaybookState("Title only") { DSBanner("Plan updated", kind: .success, systemImage: "checkmark.circle") }
        PlaybookState("Long message") {
          DSBanner(
            "Equipment missing",
            message: "Your gym has no rower today, so engine work uses the assault bike. Distances are converted to calories using the substitution table.",
            kind: .warning,
            systemImage: "exclamationmark.triangle"
          )
        }
        PlaybookState("Promo") { DSBanner("Try the full program", message: "7 days free, cancel anytime.", kind: .promo, systemImage: "sparkles") }
      }
    }
  }
}

#Preview {
  ScrollView { BannerPage().padding() }.background(Color.ds.bg.canvas)
}
