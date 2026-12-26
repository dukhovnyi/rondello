import Foundation
import Models

/// Builds a workout from templates and rules. The result still has to pass `WorkoutValidator`.
struct WorkoutBuilder {
  let content: TrainingContent

  /// Exercises of this many recent days are avoided when there is a choice.
  private static let varietyWindow: TimeInterval = 7 * 86_400

  func build(_ request: WorkoutRequest) -> WorkoutOutcome {
    if let reason = request.checkIn.restReason { return .rest(reason) }

    let draft = SessionPlanner(content: content).draft(for: request)
    if draft.returning?.reachedWeeklyLimit == true { return .rest(.weeklyLimit) }
    // The day's first workout may have been the last one of return mode, so its own mode counts too.
    if let earlier = request.earlierToday, draft.returning != nil || earlier.plan?.mode == .returning {
      return .rest(.easingBackIn)
    }

    let constraints = ExerciseConstraints(request: request, content: content, returning: draft.returning)
    var filler = SlotFiller(
      content: content,
      constraints: constraints,
      recent: request.history.filter { request.now.timeIntervalSince($0.startedAt) < Self.varietyWindow },
      seed: request.seed
    )
    let blocks = draft.blocks.compactMap { filler.fill($0) }
    let preparation = PreparationBuilder(content: content, constraints: constraints)
    let warmUp = preparation.warmUp(minutes: draft.warmUpMinutes, blocks: blocks, filler: &filler)
    let coolDown = preparation.coolDown(minutes: draft.coolDownMinutes, blocks: blocks, filler: &filler)
    return .workout(
      WorkoutPlan(
        title: SessionDraft.title(mode: draft.mode, focuses: blocks.map(focus)),
        mode: draft.mode,
        position: draft.position,
        warmUp: warmUp,
        blocks: blocks,
        coolDown: coolDown,
        contentVersion: content.contentVersion
      )
    )
  }

  private func focus(of block: WorkoutBlock) -> String {
    if block.name == SlotFiller.replacedStrengthName { return block.name }
    return content.template(block.templateID)?.focus ?? block.name
  }
}
