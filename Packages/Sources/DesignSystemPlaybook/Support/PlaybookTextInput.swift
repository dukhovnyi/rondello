import SwiftUI

/// Labeled plain text field for editing sample content.
struct PlaybookTextInput: View {
  let title: String
  @Binding var text: String

  var body: some View {
    HStack {
      Text(verbatim: title)
      TextField(text: $text) { Text(verbatim: title) }
        .multilineTextAlignment(.trailing)
        .textFieldStyle(.roundedBorder)
    }
  }
}
