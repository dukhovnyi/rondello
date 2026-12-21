import SwiftUI

/// One color token found by `PlaybookColorCatalog`, e.g. `button/primary/bg`.
struct PlaybookColorEntry: Identifiable, Equatable {
  let path: String
  let color: Color

  var id: String { path }

  /// First path component, e.g. `button`.
  var group: String { String(path.prefix { $0 != "/" }) }
}
