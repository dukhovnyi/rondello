import SwiftUI

/// Figma exercise guide `Step`: a number in an ink circle and one instruction.
public struct DSNumberedStep: View {
  private let number: Int
  private let text: LocalizedStringKey

  public init(_ number: Int, _ text: LocalizedStringKey) {
    self.number = number
    self.text = text
  }

  public var body: some View {
    HStack(alignment: .top, spacing: CGFloat.ds.spacing.m) {
      Text(verbatim: "\(number)")
        .dsTextStyle(.bodyS)
        .minimumScaleFactor(0.5)
        .foregroundStyle(Color.ds.text.inverse)
        .frame(width: 26, height: 26)
        .background(Circle().fill(Color.ds.brand.dark))
      Text(text)
        .dsTextStyle(.bodyM)
        .foregroundStyle(Color.ds.text.primary)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 26, alignment: .leading)
    }
    .accessibilityElement(children: .combine)
  }
}

#Preview("Numbered steps") {
  VStack(spacing: CGFloat.ds.spacing.m) {
    DSNumberedStep(1, "Stand tall.")
    DSNumberedStep(2, "Squat until your hip crease is below the knee. Keep your chest up and heels down.")
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
