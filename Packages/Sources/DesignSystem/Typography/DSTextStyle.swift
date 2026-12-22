import SwiftUI

/// Figma text styles: font + tracking + case.
public enum DSTextStyle: CaseIterable, Sendable {
  case display1, display2, display3, display4
  case bodyL, bodyLSemibold, bodyM, bodyMSemibold, bodyS
  case labelCaps, labelCapsL

  public var font: Font {
    switch self {
    case .display1: .ds.display1
    case .display2: .ds.display2
    case .display3: .ds.display3
    case .display4: .ds.display4
    case .bodyL: .ds.bodyL
    case .bodyLSemibold: .ds.bodyLSemibold
    case .bodyM: .ds.bodyM
    case .bodyMSemibold: .ds.bodyMSemibold
    case .bodyS: .ds.bodyS
    case .labelCaps: .ds.labelCaps
    case .labelCapsL: .ds.labelCapsL
    }
  }

  /// Letter spacing in points. Figma defines `Display/M` (-0.3), body and label styles;
  /// display 1, 2 and 4 are scaled from `Display/M` until Figma defines them.
  public var tracking: CGFloat {
    switch self {
    case .display1: -0.6
    case .display2: -0.4
    case .display3: -0.3
    case .display4: -0.2
    case .bodyL, .bodyLSemibold: -0.2
    case .bodyM, .bodyMSemibold: -0.1
    case .bodyS: 0
    case .labelCaps: 1.6
    case .labelCapsL: 1.4
    }
  }

  public var isUppercased: Bool {
    switch self {
    case .labelCaps, .labelCapsL: true
    default: false
    }
  }
}

public extension View {
  /// Applies a design-system text style (font, tracking, uppercase for labels).
  func dsTextStyle(_ style: DSTextStyle) -> some View {
    font(style.font)
      .tracking(style.tracking)
      .textCase(style.isUppercased ? .uppercase : nil)
  }

  /// Small uppercase label with wide tracking (Figma `Label/Caps`).
  func dsLabelStyle() -> some View {
    dsTextStyle(.labelCaps)
  }
}
