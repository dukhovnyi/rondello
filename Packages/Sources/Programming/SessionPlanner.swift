import Foundation
import Models
import Tagged

/// Picks the next session of the queue and fits it into the user's time.
struct SessionPlanner {
  let content: TrainingContent

  func draft(for request: WorkoutRequest) -> SessionDraft {
    let (profile, history, feeling) = (request.profile, request.history, request.checkIn.feeling)
    let rules = content.sessionRules
    let returning = ReturnStatus(rules: content.returnMode, profile: profile, history: history, now: request.now)
    let choice = TemplateChoice(
      content: content,
      constraints: ExerciseConstraints(request: request, content: content, returning: returning),
      history: history
    )

    if feeling == .notGreat || request.earlierToday != nil {
      return SessionDraft(
        mode: .light,
        position: nil,
        warmUpMinutes: rules.notGreat.warmUp,
        coolDownMinutes: rules.notGreat.coolDown,
        blocks: templates(rules.notGreat.templates).map { BlockDraft($0, volume: 1) },
        returning: returning
      )
    }

    let total = profile.schedule.sessionMinutes
    let timing = rules.timing.last { $0.sessionMinutes <= total } ?? rules.timing[0]
    let warmUp = returning == nil ? timing.warmUp : max(timing.warmUp, min(content.returnMode.warmUp, total / 4))
    let budget = total - warmUp - timing.coolDown

    let volume = (returning?.week.volume ?? 1) * (feeling == .okay ? rules.okay.volume : 1)
    var position: SessionPosition?
    var blocks: [BlockDraft] = []
    // The first session from the queue that fits the time, even in its smallest version.
    for session in upcomingSessions(profile: profile, returning: returning, history: history) {
      blocks = fit(templates(session.templates).map(choice.template), volume: volume, restPerWork: returning?.week.restPerWork, budget: budget)
      if !blocks.isEmpty {
        position = session.position
        break
      }
    }
    if returning == nil, feeling == .good {
      blocks = addFillers(to: blocks, budget: budget, isShort: total <= rules.singleBlockUpToMinutes)
    }
    return SessionDraft(
      mode: returning == nil ? .standard : .returning,
      position: position,
      warmUpMinutes: warmUp,
      coolDownMinutes: timing.coolDown,
      blocks: blocks,
      returning: returning
    )
  }

  private func templates(_ ids: [BlockTemplate.ID]) -> [BlockTemplate] {
    ids.compactMap(content.template)
  }

  // MARK: Queue

  private typealias QueuedSession = (position: SessionPosition, templates: [BlockTemplate.ID])

  /// The whole queue, starting with the session whose turn it is.
  private func upcomingSessions(
    profile: TrainingProfile,
    returning: ReturnStatus?,
    history: [Workout]
  ) -> [QueuedSession] {
    if let returning, !returning.week.sessions.isEmpty {
      return Self.queue("return", sessions: returning.week.sessions, startingAt: returning.completed)
    }

    let goal = profile.goal ?? .functionalFitness
    let schemes = content.weeks.filter { $0.goal == goal }.sorted { $0.daysPerWeek < $1.daysPerWeek }
    // More days than any scheme has simply go through the longest queue faster.
    guard let scheme = schemes.last(where: { $0.daysPerWeek <= profile.schedule.daysPerWeek }) ?? schemes.first
    else { return [] }

    var sessions = scheme.sessions
    var name = "\(goal.rawValue)-\(scheme.daysPerWeek)"
    if profile.schedule.sessionMinutes <= content.sessionRules.singleBlockUpToMinutes {
      // One block a day: every block of the scheme gets its own turn.
      let core = content.templates.filter { $0.focus == "Core" }.map(\.id)
      sessions = sessions.flatMap { $0 }.filter { !core.contains($0) }.map { [$0] }
      name += "-short"
    }

    let last = history
      .filter { $0.plan?.position != nil && $0.plan?.position?.queue != "return" }
      .max { $0.startedAt < $1.startedAt }?
      .plan?.position
    let next = if let last, last.queue == name { last.index + 1 } else { 0 }
    return Self.queue(name, sessions: sessions, startingAt: next)
  }

  private static func queue(
    _ name: String,
    sessions: [[BlockTemplate.ID]],
    startingAt start: Int
  ) -> [QueuedSession] {
    sessions.indices.map { offset in
      let index = (start + offset) % sessions.count
      return (SessionPosition(queue: name, index: index), sessions[index])
    }
  }

  // MARK: Time

  private func fit(
    _ templates: [BlockTemplate],
    volume: Double,
    restPerWork: Double?,
    budget: Int
  ) -> [BlockDraft] {
    var templates = templates
    while !templates.isEmpty {
      for step in 0...14 {
        let blocks = templates.map {
          BlockDraft($0, volume: volume * (1 - Double(step) * 0.05), restPerWork: restPerWork)
        }
        if blocks.minutes <= budget { return blocks }
      }
      // Even the smallest version does not fit: do less, not faster.
      if templates.count == 1 { break }
      templates.removeLast()
    }
    return []
  }

  private func addFillers(to blocks: [BlockDraft], budget: Int, isShort: Bool) -> [BlockDraft] {
    var blocks = blocks
    for template in templates(content.sessionRules.fillers) {
      let isCore = template.focus == "Core"
      let focuses = Set(blocks.map(\.template.focus))
      let strengthCount = blocks.count { $0.template.category == .strength && $0.template.focus != "Core" }
      let draft = BlockDraft(template, volume: 1)
      guard blocks.minutes + draft.minutes <= budget, !focuses.contains(template.focus) else { continue }
      if isCore {
        blocks.append(draft)
      } else if !isShort, strengthCount < 2, !(template.focus == "Legs" && focuses.contains("Hips")) {
        // Strength before conditioning, after the main lift.
        let index = blocks.lastIndex { $0.template.category == .strength && $0.template.focus != "Core" }
        blocks.insert(draft, at: index.map { $0 + 1 } ?? 0)
      }
    }
    return blocks
  }
}

extension [BlockDraft] {
  var minutes: Int { reduce(0) { $0 + $1.minutes } }
}
