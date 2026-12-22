import SwiftUI

/// Figma `Text Field`: uppercase label, 56 pt box, helper or error below.
/// The border turns red-2pt on focus and danger-2pt on error.
public struct DSTextField: View {
  private let label: LocalizedStringKey
  @Binding private var text: String
  private let placeholder: LocalizedStringKey
  private let helper: LocalizedStringKey?
  private let error: LocalizedStringKey?
  private let minHeight: CGFloat?

  @FocusState private var isFocused: Bool

  /// - Parameters:
  ///   - error: When non-nil, shown instead of `helper` and the field is styled as invalid.
  ///   - minHeight: Makes the field multi-line (text wraps and grows) with at least this height,
  ///     e.g. 88 for Figma's notes field. `nil` is the standard single-line 56 pt field.
  public init(
    _ label: LocalizedStringKey,
    text: Binding<String>,
    placeholder: LocalizedStringKey = "",
    helper: LocalizedStringKey? = nil,
    error: LocalizedStringKey? = nil,
    minHeight: CGFloat? = nil
  ) {
    self.minHeight = minHeight
    self.label = label
    self._text = text
    self.placeholder = placeholder
    self.helper = helper
    self.error = error
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(label)
        .dsLabelStyle()
        .foregroundStyle(Color.ds.field.label)
        .accessibilityHidden(true)

      TextField(
        text: $text,
        prompt: Text(placeholder).foregroundStyle(Color.ds.field.placeholder),
        axis: minHeight == nil ? .horizontal : .vertical
      ) {
        Text(label)
      }
      .lineLimit(minHeight == nil ? 1...1 : 2...8)
      .dsTextStyle(.bodyL)
      .foregroundStyle(Color.ds.field.fg)
      .tint(Color.ds.field.borderFocus)
      .focused($isFocused)
      .padding(.horizontal, CGFloat.ds.spacing.l)
      .padding(.vertical, CGFloat.ds.spacing.l)
      .frame(
        maxWidth: .infinity,
        minHeight: minHeight ?? CGFloat.ds.size.field,
        alignment: minHeight == nil ? .leading : .topLeading
      )
      .background(box.fill(Color.ds.field.bg))
      .overlay(box.strokeBorder(borderColor, lineWidth: isEmphasized ? CGFloat.ds.border.focus : CGFloat.ds.border.hairline))
      .contentShape(box)
      .onTapGesture { isFocused = true }

      if let message = error ?? helper {
        Text(message)
          .dsTextStyle(.bodyS)
          .foregroundStyle(error == nil ? Color.ds.field.label : Color.ds.field.error)
      }
    }
    .dsDisabledAppearance()
  }

  private var box: RoundedRectangle {
    RoundedRectangle(cornerRadius: CGFloat.ds.radius.field, style: .continuous)
  }

  private var isEmphasized: Bool { isFocused || error != nil }

  private var borderColor: DSColorToken {
    if error != nil { return Color.ds.field.borderError }
    return isFocused ? Color.ds.field.borderFocus : Color.ds.field.border
  }
}

#Preview("Text field") {
  @Previewable @State var empty = ""
  @Previewable @State var filled = "Box Poblenou"
  VStack(spacing: 24) {
    DSTextField("Gym name", text: $empty, placeholder: "Box Poblenou", helper: "Shown only to you")
    DSTextField("Gym name", text: $filled, placeholder: "Box Poblenou", helper: "Shown only to you")
    DSTextField("Gym name", text: $filled, helper: "Shown only to you", error: "Name is already used")
  }
  .padding(CGFloat.ds.spacing.margin)
  .background(Color.ds.bg.canvas)
}
