import Models
import Tagged

/// Swaps a queued template for a version made for this gym and this person.
struct TemplateChoice {
  let content: TrainingContent
  let constraints: ExerciseConstraints
  let history: [Workout]

  /// Depends only on the gym, the limitations and the history, so the preview shows what will be built.
  func template(insteadOf original: BlockTemplate) -> BlockTemplate {
    let fits = canBeDoneAsWritten(original)
    var options = content.templates.filter {
      $0.replaces?.contains(original.id) == true && canBeDoneAsWritten($0)
    }
    if fits {
      options.append(original)
    } else {
      options += content.templates.filter {
        $0.fallbackFor?.contains(original.id) == true && canBeDoneAsWritten($0)
      }
    }
    // The least used one; the first of equals.
    return options.min { uses(of: $0) < uses(of: $1) } ?? original
  }

  private func canBeDoneAsWritten(_ template: BlockTemplate) -> Bool {
    !constraints.bannedFormats.contains(template.format) && template.slots.allSatisfy { slot in
      let wanted = slot.anyOf ?? slot.prefer
      return wanted.isEmpty || wanted.contains { content.exercise($0).map(constraints.allows) == true }
    }
  }

  private func uses(of template: BlockTemplate) -> Int {
    history.reduce(0) { sum, workout in
      sum + (workout.plan?.blocks.count { $0.templateID == template.id } ?? 0)
    }
  }
}
