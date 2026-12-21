import SwiftUI

/// Labeled menu picker over a `CaseIterable` enum.
struct PlaybookPicker<Value: Hashable>: View {
  let title: String
  @Binding var selection: Value
  let options: [Value]
  let label: (Value) -> String

  var body: some View {
    HStack {
      Text(verbatim: title)
      Spacer()
      Picker(selection: $selection) {
        ForEach(options, id: \.self) { Text(verbatim: label($0)).tag($0) }
      } label: {
        Text(verbatim: title)
      }
      .pickerStyle(.menu)
    }
  }
}
