import DesignSystem
import DesignSystemPlaybook
import SwiftUI

/// Design-system Playbook: browse every component in every state, switch palette,
/// appearance and Dynamic Type. Not shipped; the Rondello app never links `DesignSystemPlaybook`.
@main struct PlaybookApp: App {
  @State private var model = PlaybookModel()

  init() {
    DSFonts.register()
  }

  var body: some Scene {
    WindowGroup {
      PlaybookRootView(model: model)
    }
  }
}
