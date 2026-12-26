import SwiftUI

/// Figma `Workout Hero`: the top of Today while a workout is going on. A running time and,
/// for a workout made of parts, a ring with one segment per part.
public struct DSWorkoutHero: View {
  private let title: LocalizedStringKey
  private let timer: Text
  private let message: LocalizedStringKey
  private let parts: [Bool]

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @ScaledMetric(relativeTo: .largeTitle) private var largeTimer: CGFloat = 40
  @ScaledMetric(relativeTo: .title2) private var smallTimer: CGFloat = 22

  /// - Parameters:
  ///   - timer: Usually `Text(startedAt, style: .timer)`.
  ///   - parts: Which parts are done, in order. Empty hides the ring and makes the time calmer.
  public init(title: LocalizedStringKey, timer: Text, message: LocalizedStringKey, parts: [Bool] = []) {
    self.title = title
    self.timer = timer
    self.message = message
    self.parts = parts
  }

  public var body: some View {
    // Very large text needs the whole width.
    let layout = dynamicTypeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: CGFloat.ds.spacing.l))
      : AnyLayout(HStackLayout(spacing: CGFloat.ds.spacing.m))
    layout {
      texts
      if !parts.isEmpty { ring }
    }
    .foregroundStyle(Color.ds.text.inverse)
    .padding(18)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      RoundedRectangle(cornerRadius: CGFloat.ds.radius.hero, style: .continuous).fill(Color.ds.card.inverseBg)
    )
  }

  private var texts: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 6) {
        Circle()
          .fill(Color.ds.brand.primary)
          .frame(width: 8, height: 8)
          .accessibilityHidden(true)
        Text("In progress")
          .dsLabelStyle()
          .opacity(0.8)
      }
      Text(title)
        .dsTextStyle(.display4)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityAddTraits(.isHeader)
      timer
        .font(.ds.metric(size: parts.isEmpty ? smallTimer : largeTimer))
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityLabel(Text("Time since the start"))
        .accessibilityValue(timer)
      Text(message)
        .dsTextStyle(.bodyS)
        .opacity(0.8)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private var ring: some View {
    let done = parts.count { $0 }
    return ZStack {
      ForEach(Array(parts.enumerated()), id: \.offset) { index, isDone in
        segment(index)
          .stroke(style: StrokeStyle(lineWidth: 14))
          .foregroundStyle(isDone ? Color.ds.brand.primary : Color.ds.text.inverse)
          .opacity(isDone ? 1 : 0.22)
      }
      .padding(7)
      VStack(spacing: 0) {
        Text(verbatim: "\(done)/\(parts.count)")
          .font(.ds.metric(size: 20))
        Text("done")
          .font(.system(size: 13))
          .opacity(0.8)
      }
    }
    .frame(width: 104, height: 104)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text("\(done) of \(parts.count) blocks done"))
  }

  /// A part of the circle from the top, clockwise, with a small gap on each side.
  private func segment(_ index: Int) -> some Shape {
    let size = 1 / CGFloat(parts.count)
    let gap: CGFloat = parts.count > 1 ? 0.008 : 0
    return Circle()
      .trim(from: CGFloat(index) * size + gap, to: CGFloat(index + 1) * size - gap)
      .rotation(.degrees(-90))
  }
}

#Preview("Workout hero") {
  VStack {
    DSWorkoutHero(
      title: "Legs & Metcon", timer: Text(verbatim: "12:34"), message: "43 min planned",
      parts: [true, false, false, false]
    )
    DSWorkoutHero(title: "Recovery walk", timer: Text(verbatim: "8:10"), message: "About 20 min, easy pace")
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
