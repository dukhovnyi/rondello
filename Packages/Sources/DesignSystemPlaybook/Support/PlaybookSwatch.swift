import DesignSystem
import SwiftUI

/// Color swatch with its token path and resolved hex value.
struct PlaybookSwatch: View {
  let entry: PlaybookColorEntry
  @Environment(\.self) private var environment

  var body: some View {
    HStack(spacing: CGFloat.ds.spacing.m) {
      RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous)
        .fill(entry.color)
        .overlay(
          RoundedRectangle(cornerRadius: CGFloat.ds.radius.button, style: .continuous)
            .strokeBorder(Color.ds.border.default, lineWidth: CGFloat.ds.border.hairline)
        )
        .frame(width: 44, height: 32)
      Text(verbatim: entry.path)
        .dsTextStyle(.bodyS)
        .foregroundStyle(Color.ds.text.primary)
      Spacer(minLength: CGFloat.ds.spacing.s)
      Text(verbatim: hex)
        .font(.system(.caption, design: .monospaced))
        .foregroundStyle(Color.ds.text.secondary)
    }
    .accessibilityElement(children: .combine)
  }

  private var hex: String {
    let resolved = entry.color.resolve(in: environment)
    func byte(_ value: Float) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
    let rgb = String(format: "#%02X%02X%02X", byte(resolved.red), byte(resolved.green), byte(resolved.blue))
    return resolved.opacity < 1 ? "\(rgb) \(Int((resolved.opacity * 100).rounded()))%" : rgb
  }
}
