/// Sections of the Playbook catalog.
public enum PlaybookGroup: String, CaseIterable, Identifiable, Sendable {
  case foundations
  case actions
  case selection
  case inputs
  case feedback
  case content
  case navigation

  public var id: Self { self }

  public var title: String { rawValue.capitalized }

  public var pages: [PlaybookPage] {
    PlaybookPage.allCases.filter { $0.group == self }
  }
}
