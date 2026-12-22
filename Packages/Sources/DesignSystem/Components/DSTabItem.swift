import SwiftUI

/// One entry of a ``DSTabBar``.
public struct DSTabItem<ID: Hashable>: Identifiable {
  public let id: ID
  let title: LocalizedStringKey
  let systemImage: String

  public init(id: ID, title: LocalizedStringKey, systemImage: String) {
    self.id = id
    self.title = title
    self.systemImage = systemImage
  }
}
