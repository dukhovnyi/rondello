---
name: training-plan-safety
description: Safety and correctness rules for training plan generation in the Rondello app - exercise library, equipment matching, template and slot based plan builder without LLM, validation and clamping, exercise substitution table, progression caps, return-after-a-break mode. Use for any work on plans, workouts, exercises, WOD formats, substitutions or progression.
---

# Training plan safety

A bad plan can injure someone. The app is not a medical device and must never behave like a coach that
invents things. These rules override convenience.

## Pipeline (no LLM in the prototype and MVP, decided 2026-12-22)

```
TrainingProfile + Gym.equipment + today's CheckIn + history + seed   (behaviour spec: docs/engine-spec.md)
        │
        ▼
WorkoutBuilder (Programming, pure, on-device), runs when the user taps Start workout
   0. check-in        warning signs or headache → no workout, rest or a recovery walk instead
   1. session queue   goal × days per week → ordered sessions; the next one after the last workout
      then fit blocks to the session minutes (warm-up and cool-down are included)
   2. slot filling    each slot asks for a role and patterns → candidates from ExerciseLibrary that
                      the gym can host, the level allows and the limitations do not exclude
   3. dosing          reps / metres / calories from the slot's work time; loads from ProgressionRules
        │
        ▼
WorkoutValidator (Programming, pure): same checks for every workout, generated or edited
   ├─ every exerciseID exists in ExerciseLibrary
   ├─ every exercise's required equipment ⊆ gym equipment (with quantities/weights)
   ├─ excluded by user limitations/injuries → reject
   ├─ volume per session/week within template limits
   ├─ loads clamped by ProgressionRules (max increase vs last logged; conservative default without history)
   └─ return mode: stricter caps and tests instead of 1RM
        │
   valid ──► Workout           invalid ──► bug: report issue, use the light bodyweight workout
```

## Rules

1. **Code builds the plan, not an LLM.** Do not add an LLM call, prompt or provider SDK to plan generation.
   If the owner reopens this decision, an LLM may only choose IDs from the library, behind our backend,
   and `WorkoutValidator` still has the last word.
2. **Deterministic and offline.** The same inputs and seed give the same workout. Variety comes from an injected
   seed and recent history, never from `Int.random` or `Date()` inside `Programming`.
3. **The validator only makes a plan safer** (remove, substitute, reduce), never heavier. An unfillable slot is
   filled from a wider candidate set or dropped; it never gets an exercise the gym cannot host.
4. **Substitutions without LLM.** "Equipment busy/missing" uses `SubstitutionTable` (exercise → ranked
   alternatives with required equipment and stimulus tag). Pure lookup, tested for every library exercise:
   each one has at least one alternative needing only bodyweight or common equipment. A swap keeps the stimulus:
   the dose is converted through work time (sled metres → lunge reps, SkiErg calories → rower calories).
5. **Return-after-a-break mode.** Conservative starting loads, baseline tests instead of asking for 1RM,
   reduced volume for the first weeks, slower progression. Numbers are owned by the product owner and
   stored in `ReturnModeRules`; do not invent new values in code reviews or prompts. If a value is missing, ask.
6. **Limitations.** User-declared injuries/limitations map to excluded movement patterns; a plan that
   contains an excluded pattern is invalid, not "warned".
7. **Generation cadence.** On Start workout, after the check-in; one full workout per day, then at most one light session
   after a warning, only a walk in return mode (decided 2026-12-26). Nothing is
   generated ahead: a calendar may only mark planned days. A started workout is stored and never rebuilt.
8. **Copy.** Plans show a short "not medical advice; stop if you feel pain" note in onboarding and settings.
   Do not write UI copy that promises results or diagnoses anything.
9. **Trademarks.** Formats may be described generically ("race simulation", "sled push"); no "CrossFit"/"HYROX"
   in brand, app name or icon. Ask before using either word in UI copy.
10. **Secrets.** No provider keys in the app binary. Anything that needs a secret goes through our backend.

11. **Content is one versioned JSON** (`training-content.json`: exercises, substitutions, templates, weeks) bundled
    with the app. `schemaVersion` guards decoding, `contentVersion` identifies the content. Later a newer version may
    be downloaded in the background; accept it only if it decodes, has a supported `schemaVersion` and passes the
    integrity tests below, otherwise keep the bundled copy. A generated workout is saved as a resolved snapshot with its
    `contentVersion`, so a content update never changes an existing workout. Never reuse or rename an exercise ID.

12. **Templates follow the gym.** `replaces` takes turns with a template when every `anyOf` slot can be filled;
   `fallbackFor` steps in when the original cannot be done as written. The owner's real workouts
   (`OwnerWorkout.swift`) are the reference: keep them possible when content changes.
   Shoulder has two levels (any load / overhead only); pain in the check-in always uses the stricter one.

## Exercise library model (shape)

```swift
public struct Exercise: Identifiable, Codable, Sendable, Equatable {
  public typealias ID = Tagged<Self, String>       // stable slug, e.g. "sled-push"
  public let id: ID
  public let name: String
  public let category: TrainingCategory            // strength, metcon, engine
  public let patterns: Set<MovementPattern>        // squat, hinge, push, pull, carry, monostructural…
  public let requiresAnyOf: [[EquipmentRequirement]] // any inner set is enough; empty = no equipment
  public let level: Level                          // beginner…advanced
  public let loadable: Bool
  public let unit: DoseUnit                        // reps, m, sec, cal
  public let secondsPerUnit: Double                // converts work time ↔ dose, also for swaps
  public let doseStep: Int
  public let maxDose: Int                          // per round
  public let stress: Set<StressTag>                // overhead, back, knee… excluded by limitations
}
```

## Tests that must exist

- Validator rejects unknown IDs, missing equipment, excluded patterns, over-volume.
- Progression clamp: table-driven over previous/proposed/no-history/return-mode.
- Every library exercise has ≥ 1 valid substitution; substitution never needs equipment the gym lacks.
- Builder yields a valid workout for each goal × days × minutes × gym × limitation, including a bodyweight-only gym.
- Same inputs and seed → identical workout.
- Warning signs and headache never yield a workout; feeling worse never makes a workout longer or harder.
- The situations in `docs/engine-examples.md`.
- Bundled JSON decodes, IDs are unique, and every referenced ID exists.
