import DesignSystem
import SwiftUI

/// Root of the Playbook app: catalog list, page navigation and the settings sheet.
public struct PlaybookRootView: View {
  @Bindable private var model: PlaybookModel

  public init(model: PlaybookModel) {
    self.model = model
  }

  public var body: some View {
    NavigationStack(path: $model.path) {
      List {
        ForEach(PlaybookGroup.allCases) { group in
          Section {
            ForEach(group.pages) { page in
              Button {
                model.pageTapped(page)
              } label: {
                PlaybookPageRow(page: page)
              }
              .listRowBackground(Rectangle().fill(Color.ds.bg.surface))
            }
          } header: {
            Text(verbatim: group.title).dsLabelStyle().foregroundStyle(Color.ds.text.secondary)
          }
        }
      }
      .scrollContentBackground(.hidden)
      .background(Color.ds.bg.canvas)
      .navigationTitle(Text(verbatim: "Playbook"))
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button {
            model.settingsButtonTapped()
          } label: {
            Label {
              Text(verbatim: "Settings")
            } icon: {
              Image(systemName: model.hasCustomSettings ? "slider.horizontal.3.circle.fill" : "slider.horizontal.3")
            }
          }
        }
      }
      .navigationDestination(for: PlaybookPage.self) { page in
        PlaybookPageView(page: page)
      }
    }
    .sheet(isPresented: $model.isSettingsPresented) {
      PlaybookSettingsView(model: model)
        .presentationDetents([.medium, .large])
    }
    .environment(\.playbookComparesAppearances, model.comparesAppearances)
    .dynamicTypeSize(model.dynamicTypeSize)
    .designSystem(theme: model.theme, appearance: model.appearance)
  }
}

#Preview {
  PlaybookRootView(model: PlaybookModel())
}
