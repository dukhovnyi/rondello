import AppFeature
import DesignSystem
import Foundation
import LiveDependencies
import SwiftUI

/// Composition root. Links every `*Live` client (through `LiveDependencies`) and hands off to `AppFeature`.
@main struct MyApp: App {
  @State private var coordinator = AppCoordinator(appVersion: Bundle.main.appVersion)

  init() {
    DSFonts.register()
  }

  var body: some Scene {
    WindowGroup {
      AppView(coordinator: coordinator)
        .designSystem(theme: .rondello, appearance: .system)
    }
  }
}

private extension Bundle {
  /// "1.0 (42)": marketing version and build number.
  var appVersion: String {
    let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
    let build = infoDictionary?["CFBundleVersion"] as? String ?? "0"
    return "\(version) (\(build))"
  }
}
