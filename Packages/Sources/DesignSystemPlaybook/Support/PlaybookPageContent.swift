import DesignSystem
import SwiftUI

/// All sections of one page, without scrolling. Public so snapshot tests can render it.
public struct PlaybookPageContent: View {
  private let page: PlaybookPage

  public init(page: PlaybookPage) {
    self.page = page
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: CGFloat.ds.spacing.xxl) {
      Text(verbatim: page.symbol)
        .font(.system(.footnote, design: .monospaced))
        .foregroundStyle(Color.ds.text.secondary)
      switch page {
      case .colors: ColorsPage()
      case .typography: TypographyPage()
      case .layout: LayoutPage()
      case .button: ButtonPage()
      case .iconButton: IconButtonPage()
      case .switcherPill: SwitcherPillPage()
      case .chip: ChipPage()
      case .toggleSwitch: SwitchPage()
      case .checkbox: CheckboxPage()
      case .radio: RadioPage()
      case .textField: TextFieldPage()
      case .progressHeader: ProgressHeaderPage()
      case .banner: BannerPage()
      case .tag: TagPage()
      case .card: CardPage()
      case .heroCard: HeroCardPage()
      case .workoutHero: WorkoutHeroPage()
      case .sessionRow: SessionRowPage()
      case .featuredCard: FeaturedCardPage()
      case .iconRow: IconRowPage()
      case .glyphItem: GlyphItemPage()
      case .glyphRow: GlyphRowPage()
      case .glyphLabel: GlyphLabelPage()
      case .glyphHero: GlyphHeroPage()
      case .numberedStep: NumberedStepPage()
      case .checklistRow: ChecklistRowPage()
      case .equipmentTile: EquipmentTilePage()
      case .listRow: ListRowPage()
      case .avatar: AvatarPage()
      case .categoryGlyph: CategoryGlyphPage()
      case .logo: LogoPage()
      case .workoutAccessory: WorkoutAccessoryPage()
      case .weekCalendar: WeekCalendarPage()
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
