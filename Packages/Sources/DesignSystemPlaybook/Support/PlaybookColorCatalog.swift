import DesignSystem
import SwiftUI

/// Lists every `Color` inside a token struct by reflection, so the Colors page can never
/// miss a token that is added to `DSColors` or `DSPalette`.
enum PlaybookColorCatalog {
  /// Semantic groups of `DSColors`; every other group is the component layer.
  static let semanticGroups: Set<String> = ["bg", "text", "border", "brand", "category", "state", "tint", "overlay"]

  static func entries(of value: Any, prefix: String = "") -> [PlaybookColorEntry] {
    Mirror(reflecting: value).children.flatMap { child -> [PlaybookColorEntry] in
      guard let label = child.label else { return [] }
      let path = prefix.isEmpty ? label : "\(prefix)/\(label)"
      if let color = child.value as? Color {
        return [PlaybookColorEntry(path: path, color: color)]
      }
      return entries(of: child.value, prefix: path)
    }
  }

  /// Entries grouped by their first path component, in declaration order.
  static func grouped(_ entries: [PlaybookColorEntry]) -> [(group: String, entries: [PlaybookColorEntry])] {
    var order: [String] = []
    var byGroup: [String: [PlaybookColorEntry]] = [:]
    for entry in entries {
      if byGroup[entry.group] == nil { order.append(entry.group) }
      byGroup[entry.group, default: []].append(entry)
    }
    return order.map { ($0, byGroup[$0] ?? []) }
  }
}
