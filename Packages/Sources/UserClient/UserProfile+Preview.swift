import Foundation
import Models

extension UserProfile {
  /// Fixed sample for SwiftUI previews. Tests use `TestSupport`'s `.mock`.
  public static let preview = UserProfile(
    id: ID(UUID(uuidString: "5A1D0F2E-6B3C-4E8A-9D21-7C4F0B9E1A11")!),  // preview-only literal
    displayName: "Alex",
    unitSystem: .metric,
    createdAt: Date(timeIntervalSince1970: 1_767_225_600),
    updatedAt: Date(timeIntervalSince1970: 1_767_225_600)
  )
}
