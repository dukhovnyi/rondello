import DesignSystem
import SwiftUI

struct PlaybookSettingsView: View {
  @Bindable var model: PlaybookModel

  var body: some View {
    NavigationStack {
      Form {
        Section {
          Picker(selection: $model.palette) {
            ForEach(PlaybookPalette.allCases) { Text(verbatim: $0.title).tag($0) }
          } label: {
            Text(verbatim: "Palette")
          }
          .pickerStyle(.segmented)
        } header: {
          Text(verbatim: "Palette")
        }

        Section {
          Picker(selection: $model.appearance) {
            ForEach(DSAppearance.allCases) { Text(verbatim: $0.title).tag($0) }
          } label: {
            Text(verbatim: "Appearance")
          }
          .pickerStyle(.segmented)
          Toggle(isOn: $model.comparesAppearances) {
            Text(verbatim: "Show light and dark side by side")
          }
        } header: {
          Text(verbatim: "Appearance")
        }

        Section {
          Picker(selection: $model.dynamicTypeSize) {
            ForEach(DynamicTypeSize.allCases, id: \.self) { size in
              Text(verbatim: size.playbookTitle).tag(size)
            }
          } label: {
            Text(verbatim: "Text size")
          }
        } header: {
          Text(verbatim: "Dynamic Type")
        }

        Section {
          Button(role: .destructive) {
            model.resetSettingsButtonTapped()
          } label: {
            Text(verbatim: "Reset to defaults")
          }
          .disabled(!model.hasCustomSettings)
        }
      }
      .navigationTitle(Text(verbatim: "Settings"))
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button {
            model.settingsDoneButtonTapped()
          } label: {
            Text(verbatim: "Done")
          }
        }
      }
    }
  }
}
