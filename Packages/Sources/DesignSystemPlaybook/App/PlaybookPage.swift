/// One Playbook screen per foundation or component.
public enum PlaybookPage: String, CaseIterable, Identifiable, Hashable, Sendable {
  // Foundations
  case colors, typography, layout
  // Actions
  case button, iconButton, switcherPill
  // Selection
  case chip, equipmentTile, toggleSwitch, checkbox, radio
  // Inputs
  case textField, progressHeader
  // Feedback
  case banner, tag
  // Content
  case card, heroCard, workoutHero, sessionRow, featuredCard, checklistRow, listRow, iconRow, glyphItem, glyphRow, glyphLabel, glyphHero, numberedStep
  case avatar, categoryGlyph, logo
  // Navigation
  case workoutAccessory, weekCalendar

  public var id: Self { self }

  public var group: PlaybookGroup {
    switch self {
    case .colors, .typography, .layout: .foundations
    case .button, .iconButton, .switcherPill: .actions
    case .chip, .equipmentTile, .toggleSwitch, .checkbox, .radio: .selection
    case .textField, .progressHeader: .inputs
    case .banner, .tag: .feedback
    case .card, .heroCard, .workoutHero, .sessionRow, .featuredCard, .checklistRow, .listRow, .iconRow, .glyphItem, .glyphRow,
      .glyphLabel, .glyphHero, .numberedStep, .avatar, .categoryGlyph, .logo:
      .content
    case .workoutAccessory, .weekCalendar: .navigation
    }
  }

  public var title: String {
    switch self {
    case .colors: "Colors"
    case .typography: "Typography"
    case .layout: "Spacing & Radii"
    case .button: "Button"
    case .iconButton: "Icon Button"
    case .switcherPill: "Switcher Pill"
    case .chip: "Chip"
    case .equipmentTile: "Equipment Tile"
    case .toggleSwitch: "Switch"
    case .checkbox: "Checkbox"
    case .radio: "Radio"
    case .textField: "Text Field"
    case .progressHeader: "Progress Header"
    case .banner: "Banner"
    case .tag: "Tag"
    case .card: "Card"
    case .heroCard: "Hero Card"
    case .workoutHero: "Workout Hero"
    case .sessionRow: "Session Row"
    case .featuredCard: "Featured Card"
    case .iconRow: "Icon Row"
    case .glyphItem: "Glyph Item"
    case .glyphRow: "Glyph Row"
    case .glyphLabel: "Glyph Label"
    case .glyphHero: "Glyph Hero"
    case .numberedStep: "Numbered Step"
    case .checklistRow: "Checklist Row"
    case .listRow: "List Row"
    case .avatar: "Avatar"
    case .categoryGlyph: "Category Glyph"
    case .logo: "Logo"
    case .workoutAccessory: "Workout Accessory"
    case .weekCalendar: "Week Calendar"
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
    case .switcherPill: "DSSwitcherPill"
    case .chip: "DSChip"
    case .equipmentTile: "DSEquipmentTile"
    case .toggleSwitch: ".toggleStyle(.dsSwitch)"
    case .checkbox: ".toggleStyle(.dsCheckbox)"
    case .radio: ".toggleStyle(.dsRadio)"
    case .textField: "DSTextField"
    case .progressHeader: "DSProgressHeader"
    case .banner: "DSBanner"
    case .tag: "DSTag"
    case .card: "DSCard"
    case .heroCard: "DSHeroCard"
    case .workoutHero: "DSWorkoutHero"
    case .sessionRow: "DSSessionRow"
    case .featuredCard: "DSFeaturedCard"
    case .iconRow: "DSIconRow"
    case .glyphItem: "DSGlyphItem"
    case .glyphRow: "DSGlyphRow"
    case .glyphLabel: "DSGlyphLabel"
    case .glyphHero: "DSGlyphHero"
    case .numberedStep: "DSNumberedStep"
    case .checklistRow: "DSChecklistRow"
    case .listRow: "DSListRow"
    case .avatar: "DSAvatar"
    case .categoryGlyph: "DSCategoryGlyph"
    case .logo: "DSLogo, DSAppIcon"
    case .workoutAccessory: "DSWorkoutAccessory"
    case .weekCalendar: "DSWeekCalendar"
    }
  }

  public var systemImage: String {
    switch self {
    case .colors: "paintpalette"
    case .typography: "textformat"
    case .layout: "ruler"
    case .button: "rectangle.fill"
    case .iconButton: "plus.circle.fill"
    case .switcherPill: "chevron.down.circle"
    case .chip: "capsule"
    case .equipmentTile: "square.grid.3x3"
    case .toggleSwitch: "switch.2"
    case .checkbox: "checkmark.square"
    case .radio: "smallcircle.filled.circle"
    case .textField: "character.cursor.ibeam"
    case .progressHeader: "chart.bar.xaxis"
    case .banner: "info.circle"
    case .tag: "tag"
    case .card: "rectangle.on.rectangle"
    case .heroCard: "sparkles.rectangle.stack"
    case .workoutHero: "timer"
    case .sessionRow: "checkmark.circle"
    case .featuredCard: "star.square"
    case .iconRow: "list.bullet"
    case .glyphItem: "square.grid.2x2"
    case .glyphRow: "list.dash.header.rectangle"
    case .glyphLabel: "square.text.square"
    case .glyphHero: "photo.artframe"
    case .numberedStep: "list.number"
    case .checklistRow: "checklist"
    case .listRow: "list.bullet.rectangle"
    case .avatar: "person.crop.circle"
    case .categoryGlyph: "circle.grid.cross"
    case .logo: "circle.circle"
    case .workoutAccessory: "dock.rectangle"
    case .weekCalendar: "calendar"
    }
  }
}
