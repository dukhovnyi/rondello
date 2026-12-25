import DesignSystem
import SwiftUI

struct EquipmentTilePage: View {
  @State private var selected: Set<String> = ["Rower", "Running route"]

  /// Stand-ins: the real glyphs live in `GymsFeature`.
  private let items: [(title: String, symbol: String)] = [
    ("Rower", "figure.rower"),
    ("BikeErg", "bicycle"),
    ("Running route", "figure.run"),
  ]

  var body: some View {
    PlaybookSection("States", note: "Tap a tile. Glyphs here are stand-ins.") {
      HStack(spacing: 10) {
        ForEach(items, id: \.title) { item in
          DSEquipmentTile(
            "\(item.title)",
            glyph: Image(systemName: item.symbol),
            isSelected: selected.contains(item.title)
          ) {
            selected.formSymmetricDifference([item.title])
          }
        }
      }
    }
  }
}

#Preview {
  ScrollView { EquipmentTilePage().padding() }.background(Color.ds.bg.canvas)
}
