import SwiftUI

/// Type-safe path into `DSColors`, giving `Color.ds.<group>.<token>` autocompletion that always
/// matches the token structure: a path that ends on a `Color` becomes a `DSColorToken`.
@dynamicMemberLookup
public struct DSColorPath<Value>: Sendable {
  let get: @Sendable (DSColors) -> Value

  public subscript(dynamicMember keyPath: KeyPath<Value, Color> & Sendable) -> DSColorToken {
    let get = self.get
    return DSColorToken { get($0)[keyPath: keyPath] }
  }

  public subscript<Child>(dynamicMember keyPath: KeyPath<Value, Child> & Sendable) -> DSColorPath<Child> {
    let get = self.get
    return DSColorPath<Child> { get($0)[keyPath: keyPath] }
  }
}

public extension Color {
  /// Design-system color tokens (semantic and component layers).
  ///
  /// ```swift
  /// Text("Today").foregroundStyle(Color.ds.text.primary)
  /// RoundedRectangle(cornerRadius: CGFloat.ds.radius.card).fill(Color.ds.card.bg)
  /// ```
  static let ds = DSColorPath<DSColors> { $0 }
}
