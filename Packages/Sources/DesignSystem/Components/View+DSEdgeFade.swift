import SwiftUI

public extension View {
  /// Lets scrolling content run under the status bar, softly blurred so the clock stays readable.
  func dsStatusBarFade() -> some View {
    overlay(alignment: .top) {
      GeometryReader { proxy in
        // Gradual, not a solid strip: the content should be seen moving under the clock.
        let height = proxy.safeAreaInsets.top + CGFloat.ds.spacing.l
        ZStack {
          Rectangle()
            .fill(.ultraThinMaterial)
            .mask { LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom) }
          Rectangle()
            .fill(Color.ds.bg.canvas)
            .mask {
              LinearGradient(
                colors: [.black.opacity(0.7), .black.opacity(0.45), .clear], startPoint: .top, endPoint: .bottom
              )
            }
        }
        .frame(height: height)
        .offset(y: -proxy.safeAreaInsets.top)
      }
      .allowsHitTesting(false)
      .accessibilityHidden(true)
    }
  }
}

/// Blurred canvas color with a soft inner side. Goes behind what is pinned over scrolling content.
public struct DSEdgeFade: View {
  private let edge: VerticalEdge

  public init(edge: VerticalEdge) {
    self.edge = edge
  }

  public var body: some View {
    Rectangle()
      .fill(.ultraThinMaterial)
      .overlay(Color.ds.bg.canvas.opacity(0.8))
      .mask {
        VStack(spacing: 0) {
          if edge == .bottom { feather }
          Rectangle()
          if edge == .top { feather.scaleEffect(y: -1) }
        }
      }
  }

  private var feather: some View {
    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
      .frame(height: CGFloat.ds.spacing.m)
  }
}
