import SwiftUI

/// Figma `Tab Bar`: icon and caps label per tab, with a brand-colored indicator above the active one.
///
/// Place it at the bottom of the screen; the background extends under the home indicator.
public struct DSTabBar<ID: Hashable>: View {
  private let items: [DSTabItem<ID>]
  private let selection: ID
  private let onSelect: (ID) -> Void

  public init(items: [DSTabItem<ID>], selection: ID, onSelect: @escaping (ID) -> Void) {
    self.items = items
    self.selection = selection
    self.onSelect = onSelect
  }

  public var body: some View {
    HStack(spacing: 0) {
      ForEach(items) { item in
        tab(item)
      }
    }
    .padding(.horizontal, CGFloat.ds.spacing.l)
    .frame(maxWidth: .infinity)
    .background(Color.ds.tabbar.bg, ignoresSafeAreaEdges: .bottom)
    .overlay(alignment: .top) {
      Rectangle()
        .fill(Color.ds.tabbar.border)
        .frame(height: CGFloat.ds.border.hairline)
        .allowsHitTesting(false)
    }
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isTabBar)
  }

  private func tab(_ item: DSTabItem<ID>) -> some View {
    let isActive = item.id == selection
    return Button {
      onSelect(item.id)
    } label: {
      VStack(spacing: 3) {
        Image(systemName: item.systemImage)
          .font(.system(size: 20, weight: .medium))
          .frame(width: 24, height: 24)
          .overlay(alignment: .topTrailing) {
            if item.status != nil {
              Circle()
                .fill(Color.ds.brand.primary)
                .frame(width: 8, height: 8)
                .offset(x: 4, y: -1)
            }
          }
        Text(item.title)
          .font(.system(size: 10, weight: .semibold))
          .tracking(1.6)
          .textCase(.uppercase)
          .lineLimit(1)
          .frame(height: 14)
      }
      .foregroundStyle(isActive ? Color.ds.tabbar.active : Color.ds.tabbar.inactive)
      .padding(.top, CGFloat.ds.spacing.m)
      .frame(maxWidth: .infinity)
      .frame(height: 58, alignment: .top)
      .overlay(alignment: .top) {
        if isActive {
          Rectangle()
            .fill(Color.ds.tabbar.indicator)
            .frame(width: 28, height: 3)
        }
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text(item.title))
    .accessibilityValue(item.status.map { Text($0) } ?? Text(verbatim: ""))
    .accessibilityAddTraits(isActive ? .isSelected : [])
    // The label is a fixed size, like the system tab bar: long-press shows it large instead.
    .accessibilityShowsLargeContentViewer {
      Label(item.title, systemImage: item.systemImage)
    }
  }
}

#Preview("Tab bar") {
  @Previewable @State var selection = 0
  VStack {
    Spacer()
    DSTabBar(
      items: [
        DSTabItem(id: 0, title: "Today", systemImage: "bolt"),
        DSTabItem(id: 1, title: "Plan", systemImage: "calendar"),
      ],
      selection: selection
    ) { selection = $0 }
  }
  .background(Color.ds.bg.canvas)
}
