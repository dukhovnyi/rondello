import DesignSystem
import SwiftUI

struct LayoutPage: View {
  private let spacing: [(String, CGFloat)] = [
    ("xs", CGFloat.ds.spacing.xs), ("s", CGFloat.ds.spacing.s), ("m", CGFloat.ds.spacing.m),
    ("l", CGFloat.ds.spacing.l), ("xl", CGFloat.ds.spacing.xl), ("xxl", CGFloat.ds.spacing.xxl),
    ("margin", CGFloat.ds.spacing.margin),
  ]
  private let radii: [(String, CGFloat)] = [
    ("tag", CGFloat.ds.radius.tag), ("button", CGFloat.ds.radius.button), ("control", CGFloat.ds.radius.control),
    ("card", CGFloat.ds.radius.card), ("field", CGFloat.ds.radius.field), ("banner", CGFloat.ds.radius.banner),
  ]
  private let sizes: [(String, CGFloat)] = [
    ("hitTarget", CGFloat.ds.size.hitTarget), ("iconButton", CGFloat.ds.size.iconButton),
    ("buttonSmall", CGFloat.ds.size.buttonSmall), ("buttonLarge", CGFloat.ds.size.buttonLarge),
    ("field", CGFloat.ds.size.field),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      PlaybookSection("Spacing", note: "CGFloat.ds.spacing") {
        ForEach(spacing, id: \.0) { name, value in
          row(name, value) {
            Rectangle().fill(Color.ds.brand.primary).frame(width: value, height: 16)
          }
        }
      }
      PlaybookSection("Radii", note: "CGFloat.ds.radius; chips use Capsule") {
        ForEach(radii, id: \.0) { name, value in
          row(name, value) {
            RoundedRectangle(cornerRadius: value, style: .continuous)
              .strokeBorder(Color.ds.border.strong, lineWidth: CGFloat.ds.border.emphasis)
              .frame(width: 64, height: 40)
          }
        }
      }
      PlaybookSection("Sizes", note: "CGFloat.ds.size (heights)") {
        ForEach(sizes, id: \.0) { name, value in
          row(name, value) {
            Rectangle().fill(Color.ds.tint.primary)
              .overlay(Rectangle().strokeBorder(Color.ds.brand.primary, lineWidth: 1))
              .frame(width: 64, height: value)
          }
        }
      }
    }
  }

  private func row(_ name: String, _ value: CGFloat, @ViewBuilder sample: () -> some View) -> some View {
    HStack(spacing: CGFloat.ds.spacing.m) {
      Text(verbatim: "\(name) · \(Int(value))")
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.primary)
        .frame(width: 120, alignment: .leading)
      sample()
      Spacer(minLength: 0)
    }
  }
}

#Preview {
  ScrollView { LayoutPage().padding() }.background(Color.ds.bg.canvas)
}
