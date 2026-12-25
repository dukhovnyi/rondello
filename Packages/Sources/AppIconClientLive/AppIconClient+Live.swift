import AppIconClient
import Dependencies
import UIKit

extension AppIconClient: DependencyKey {
  public static let liveValue = AppIconClient(
    current: {
      await MainActor.run {
        let name = UIApplication.shared.alternateIconName
        return AppIcon.allCases.first { $0.alternateIconName == name } ?? .light
      }
    },
    set: { try await change(to: $0) }
  )
}

@MainActor private func change(to icon: AppIcon) async throws {
  try await UIApplication.shared.setAlternateIconName(icon.alternateIconName)
}

private extension AppIcon {
  /// The icon set in the app's asset catalog; `nil` is the main one.
  var alternateIconName: String? {
    switch self {
    case .light: nil
    case .dark: "AppIconDark"
    }
  }
}
