/// One Playbook screen per foundation or component.
public enum PlaybookPage: String, CaseIterable, Identifiable, Hashable, Sendable {
  // Foundations
  case colors, typography, layout
  // Actions
  case button, iconButton
  // Selection
  case chip, toggleSwitch, checkbox, radio
  // Inputs
  case textField, progressHeader
  // Feedback
  case banner, tag
  // Content
  case card, listRow, avatar, categoryGlyph, logo
  // Navigation
  case tabBar

  public var id: Self { self }

  public var group: PlaybookGroup {
    switch self {
    case .colors, .typography, .layout: .foundations
    case .button, .iconButton: .actions
    case .chip, .toggleSwitch, .checkbox, .radio: .selection
    case .textField, .progressHeader: .inputs
    case .banner, .tag: .feedback
    case .card, .listRow, .avatar, .categoryGlyph, .logo: .content
    case .tabBar: .navigation
    }
  }

  public var title: String {
    switch self {
    case .colors: "Colors"
    case .typography: "Typography"
    case .layout: "Spacing & Radii"
    case .button: "Button"
    case .iconButton: "Icon Button"
    case .chip: "Chip"
    case .toggleSwitch: "Switch"
    case .checkbox: "Checkbox"
    case .radio: "Radio"
    case .textField: "Text Field"
    case .progressHeader: "Progress Header"
    case .banner: "Banner"
    case .tag: "Tag"
    case .card: "Card"
    case .listRow: "List Row"
    case .avatar: "Avatar"
    case .categoryGlyph: "Category Glyph"
    case .logo: "Logo"
    case .tabBar: "Tab Bar"
    }
  }

  /// The public API the page demonstrates.
  public var symbol: String {
    switch self {
    case .colors: "Color.ds"
    case .typography: "dsTextStyle(_:), Font.ds"
    case .layout: "CGFloat.ds"
    case .button: "DSButton, .buttonStyle(.ds())"
    case .iconButton: "DSIconButton"
    case .chip: "DSChip"
    case .toggleSwitch: ".toggleStyle(.dsSwitch)"
    case .checkbox: ".toggleStyle(.dsCheckbox)"
    case .radio: ".toggleStyle(.dsRadio)"
    case .textField: "DSTextField"
    case .progressHeader: "DSProgressHeader"
    case .banner: "DSBanner"
    case .tag: "DSTag"
    case .card: "DSCard"
    case .listRow: "DSListRow"
    case .avatar: "DSAvatar"
    case .categoryGlyph: "DSCategoryGlyph"
    case .logo: "DSLogo"
    case .tabBar: "DSTabBar"
    }
  }

  public var systemImage: String {
    switch self {
    case .colors: "paintpalette"
    case .typography: "textformat"
    case .layout: "ruler"
    case .button: "rectangle.fill"
    case .iconButton: "plus.circle.fill"
    case .chip: "capsule"
    case .toggleSwitch: "switch.2"
    case .checkbox: "checkmark.square"
    case .radio: "smallcircle.filled.circle"
    case .textField: "character.cursor.ibeam"
    case .progressHeader: "chart.bar.xaxis"
    case .banner: "info.circle"
    case .tag: "tag"
    case .card: "rectangle.on.rectangle"
    case .listRow: "list.bullet.rectangle"
    case .avatar: "person.crop.circle"
    case .categoryGlyph: "circle.grid.cross"
    case .logo: "circle.circle"
    case .tabBar: "dock.rectangle"
    }
  }
}
