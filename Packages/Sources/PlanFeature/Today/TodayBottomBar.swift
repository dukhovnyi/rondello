import DesignSystem
import SwiftUI

/// Buttons pinned above the tab bar, over the scrolling day.
struct TodayBottomBar<Content: View>: View {
  var bottomPadding = CGFloat.ds.spacing.m
  @ViewBuilder let content: Content

  var body: some View {
    VStack(spacing: 0) { content }
      .padding(.horizontal, CGFloat.ds.spacing.margin)
      .padding(.top, CGFloat.ds.spacing.m)
      .padding(.bottom, bottomPadding)
      .background(Color.ds.bg.canvas)
      .overlay(alignment: .top) {
        Rectangle()
          .fill(Color.ds.border.default)
          .frame(height: CGFloat.ds.border.hairline)
      }
  }
}
