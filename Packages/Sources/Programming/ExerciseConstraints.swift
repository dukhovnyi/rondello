import Models
import Tagged

/// Hard limits on what may appear in today's workout. Shared by the builder and the validator.
public struct ExerciseConstraints: Sendable {
  public var equipment: Set<Equipment>
  public var maxLevel: Int
  public var excludedStress: Set<StressTag>
  public var excludedPatterns: Set<MovementPattern>
  public var excludedExercises: Set<Exercise.ID>
  /// `nil` means no cap.
  public var maxRunSeconds: Double?
  public var bannedFormats: Set<BlockFormat>
  /// Share of a template's volume allowed this week.
  public var maxVolume: Double
  /// Cap on top of the template's own; `nil` means none.
  public var maxRpe: Int?
  public var rpeReduction: Int
  public var defaultRpeCap: Int

  public init(request: WorkoutRequest, content: TrainingContent) {
    let returning = ReturnStatus(
      rules: content.returnMode, profile: request.profile, history: request.history, now: request.now
    )
    self.init(request: request, content: content, returning: returning)
  }

  init(request: WorkoutRequest, content: TrainingContent, returning: ReturnStatus?) {
    equipment = request.equipment
    let level = switch request.profile.experience {
    case .new, nil: 1
    case .some?: 2
    case .experienced: 3
    }
    maxLevel = returning == nil ? level : min(level, content.returnMode.maxLevel)
    excludedStress = content.excludedStress(for: request.profile.limitations)
      // Pain today is always taken in full, whatever the profile allows.
      .union(content.excludedStress(for: request.checkIn.pain))
    excludedPatterns = returning?.week.bannedPatterns ?? []
    excludedExercises = returning == nil ? [] : content.returnMode.excludedExercises
    maxRunSeconds = returning == nil ? nil : content.returnMode.maxRunSeconds
    bannedFormats = returning?.week.bannedFormats ?? []
    maxVolume = returning?.week.volume ?? 1
    maxRpe = returning?.week.rpeCap
    rpeReduction = request.checkIn.feeling == .okay ? content.sessionRules.okay.rpeReduction : 0
    defaultRpeCap = content.sessionRules.defaultRpeCap
  }

  public func rpeCap(for template: BlockTemplate) -> Int {
    min(template.rpeCap ?? defaultRpeCap, maxRpe ?? .max) - rpeReduction
  }

  public func allows(_ exercise: Exercise) -> Bool {
    exercise.isAvailable(with: equipment)
      && exercise.level <= maxLevel
      && exercise.stress.isDisjoint(with: excludedStress)
      && exercise.patterns.isDisjoint(with: excludedPatterns)
      && !excludedExercises.contains(exercise.id)
  }
}
