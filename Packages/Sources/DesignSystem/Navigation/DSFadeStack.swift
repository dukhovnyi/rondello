import SwiftUI

/// A navigation stack that cross-fades between screens, driven by a `path` array like
/// `NavigationStack(path:)`: append to push, remove the last item to pop.
/// No navigation bar and no edge-swipe back; screens provide their own back control.
///
/// Covered screens stay in the hierarchy (hidden, not hit-testable, hidden from VoiceOver), so they
/// keep their scroll position and text input when the user goes back, as with a system stack.
public struct DSFadeStack<Item: Hashable, Root: View, Destination: View>: View {
  /// Length of the cross-fade.
  public static var duration: TimeInterval { 0.3 }

  private let path: [Item]
  private let root: Root
  private let destination: (Item) -> Destination

  public init(
    path: [Item],
    @ViewBuilder root: () -> Root,
    @ViewBuilder destination: @escaping (Item) -> Destination
  ) {
    self.path = path
    self.root = root()
    self.destination = destination
  }

  public var body: some View {
    ZStack {
      layer(root, isTop: path.isEmpty)
        .zIndex(0)
      ForEach(Array(path.enumerated()), id: \.element) { index, item in
        layer(destination(item), isTop: index == path.count - 1)
          // Later screens draw above earlier ones, also while a popped screen fades out.
          .zIndex(Double(index + 1))
          .transition(.opacity)
      }
    }
    .animation(.easeInOut(duration: Self.duration), value: path)
  }

  private func layer(_ content: some View, isTop: Bool) -> some View {
    content
      .opacity(isTop ? 1 : 0)
      .allowsHitTesting(isTop)
      .accessibilityHidden(!isTop)
  }
}

#Preview("Fade stack") {
  @Previewable @State var path: [Int] = []
  DSFadeStack(path: path) {
    DSStepScreen(title: "Root") {
      EmptyView()
    } footer: {
      DSButton("Push") { path.append(1) }
    }
  } destination: { number in
    DSStepScreen(title: "Step \(number)") {
      DSButton("Back", variant: .outline) { path.removeLast() }
    } footer: {
      DSButton("Push") { path.append(number + 1) }
    }
  }
  .background(Color.ds.bg.canvas)
}
