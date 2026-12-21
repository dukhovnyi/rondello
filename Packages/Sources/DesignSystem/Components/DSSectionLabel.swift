import DesignSystem
import SwiftUI

/// Small uppercase label above a group of controls ("DAYS PER WEEK").
public struct DSSectionLabel: View {
  private let title: LocalizedStringKey

  public init(_ title: LocalizedStringKey) {
    self.title = title
  }

  public var body: some View {
    Text(title)
      .dsLabelStyle()
      .foregroundStyle(Color.ds.text.secondary)
      .accessibilityAddTraits(.isHeader)
  }
}
