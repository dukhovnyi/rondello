import SwiftUI

/// One entry of a ``DSTabBar``.
public struct DSTabItem<ID: Hashable>: Identifiable {
  public let id: ID
  let title: LocalizedStringKey
  let systemImage: String
  let status: LocalizedStringKey?

  /// - Parameter status: something is going on in this tab. Shows a dot; VoiceOver reads the text.
  public init(id: ID, title: LocalizedStringKey, systemImage: String, status: LocalizedStringKey? = nil) {
    self.id = id
    self.title = title
    self.systemImage = systemImage
    self.status = status
  }
}
