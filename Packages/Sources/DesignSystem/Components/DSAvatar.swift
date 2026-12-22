import SwiftUI

/// Figma `Avatar`: brand-colored circle with the first letter of a name, or a person icon without one.
/// Decorative: show the name next to it.
public struct DSAvatar: View {
  private let name: String?

  public init(name: String?) {
    self.name = name
  }

  public var body: some View {
    Group {
      if let initial {
        Text(verbatim: initial)
          .dsTextStyle(.display3)
      } else {
        Image(systemName: "person.fill")
          .font(.system(size: 24, weight: .semibold))
      }
    }
    // The circle has a fixed size, so its content does too.
    .dynamicTypeSize(.large)
    .foregroundStyle(Color.ds.text.onPrimary)
    .frame(width: CGFloat.ds.size.avatar, height: CGFloat.ds.size.avatar)
    .background(Circle().fill(Color.ds.brand.primary))
    .accessibilityHidden(true)
  }

  private var initial: String? {
    name?.trimmingCharacters(in: .whitespacesAndNewlines).first.map { String($0).uppercased() }
  }
}

#Preview("Avatar") {
  HStack(spacing: 20) {
    DSAvatar(name: "Alex")
    DSAvatar(name: nil)
  }
  .padding()
  .background(Color.ds.bg.canvas)
}
