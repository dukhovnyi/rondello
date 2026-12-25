/// Asks the list to show an entry. The number makes a second tap on the same day scroll again.
public struct PlanScrollRequest: Hashable, Sendable {
  public let entryID: PlanEntry.ID
  public let number: Int
  public let isAnimated: Bool
}
