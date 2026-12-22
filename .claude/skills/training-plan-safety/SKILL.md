---
name: training-plan-safety
description: Safety and correctness rules for training plan generation in the RONDA app - exercise library, equipment matching, template and slot based plan builder without LLM, validation and clamping, exercise substitution table, progression caps, return-after-a-break mode. Use for any work on plans, workouts, exercises, WOD formats, substitutions or progression.
---

# Training plan safety

A bad plan can injure someone. The app is not a medical device and must never behave like a coach that
invents things. These rules override convenience.

## Pipeline (no LLM in the prototype and MVP, decided 2026-12-22)

```
UserProfile + Gym.equipment + history + seed
        │
        ▼
PlanBuilder (Programming, pure, on-device)
   1. week skeleton   goal × days per week → ordered session templates
   2. slot filling    each slot asks for a role and patterns → candidates from ExerciseLibrary that
                      the gym can host, the level allows and the limitations do not exclude
   3. dosing          reps / metres / calories from the slot's work time; loads from ProgressionRules
        │
        ▼
PlanValidator (Programming, pure): same checks for every plan, generated or edited
   ├─ every exerciseID exists in ExerciseLibrary
   ├─ every exercise's required equipment ⊆ gym equipment (with quantities/weights)
   ├─ excluded by user limitations/injuries → reject
   ├─ volume per session/week within template limits
   ├─ loads clamped by ProgressionRules (max increase vs last logged; conservative default without history)
   └─ return mode: stricter caps and tests instead of 1RM
        │
   valid ──► WeekPlan          invalid ──► bug: report issue, use the bodyweight-only week
```

## Rules

1. **Code builds the plan, not an LLM.** Do not add an LLM call, prompt or provider SDK to plan generation.
   If the owner reopens this decision, an LLM may only choose IDs from the library, behind our backend,
   and `PlanValidator` still has the last word.
2. **Deterministic and offline.** The same inputs and seed give the same week. Variety comes from an injected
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
7. **Generation cadence.** Weekly and on gym change, not on every app open (a stable week the user can trust).
8. **Copy.** Plans show a short "not medical advice; stop if you feel pain" note in onboarding and settings.
   Do not write UI copy that promises results or diagnoses anything.
9. **Trademarks.** Formats may be described generically ("race simulation", "sled push"); no "CrossFit"/"HYROX"
   in brand, app name or icon. Ask before using either word in UI copy.
10. **Secrets.** No provider keys in the app binary. Anything that needs a secret goes through our backend.

11. **Content is one versioned JSON** (`training-content.json`: exercises, substitutions, templates, weeks) bundled
    with the app. `schemaVersion` guards decoding, `contentVersion` identifies the content. Later a newer version may
    be downloaded in the background; accept it only if it decodes, has a supported `schemaVersion` and passes the
    integrity tests below, otherwise keep the bundled copy. A generated week is saved as a resolved snapshot with its
    `contentVersion`, so a content update never changes an existing week. Never reuse or rename an exercise ID.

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
- Builder yields a valid week for each goal × days-per-week × gym fixture, including a bodyweight-only gym.
- Same inputs and seed → identical week; switching gym changes only what the new gym cannot host.
- Bundled JSON decodes, IDs are unique, and every referenced ID exists.
