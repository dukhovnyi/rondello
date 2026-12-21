import Foundation
import Models

extension Gym {
  /// Fixed sample for SwiftUI previews. Tests use `TestSupport`'s `.mock`.
  public static let preview = Gym(
    id: ID(UUID(uuidString: "0B1E5C2A-3D4F-4A6B-8C9D-1E2F3A4B5C6D")!),  // preview-only literal
    name: "Box Poblenou",
    template: .raceReady,
    createdAt: Date(timeIntervalSince1970: 1_767_225_600),
    updatedAt: Date(timeIntervalSince1970: 1_767_225_600)
  )
}
