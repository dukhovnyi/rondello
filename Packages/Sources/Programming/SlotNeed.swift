import Models

/// What a slot asks for once the block's volume is known.
struct SlotNeed {
  let slot: BlockSlot
  let workSeconds: Double
  let scheme: [Int]?
  let rounds: Int
  /// Rounds of an AMRAP are unknown, so its whole time is the upper bound.
  let amrapSeconds: Double?

  init(slot: BlockSlot, draft: BlockDraft) {
    self.slot = slot
    workSeconds = (slot.workSeconds ?? 0) * draft.workScale
    scheme = draft.scheme
    rounds = draft.rounds ?? 1
    amrapSeconds = draft.template.format == .amrap ? Double(draft.minutes) * 60 : nil
  }
}
