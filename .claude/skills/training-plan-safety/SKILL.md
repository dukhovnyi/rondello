---
name: training-plan-safety
description: Safety and correctness rules for training plan generation in the RONDA app - exercise library, equipment matching, rule-based plan builder, LLM as selector with JSON schema output, validation and clamping, exercise substitution table, progression caps, return-after-a-break mode. Use for any work on plans, workouts, exercises, WOD formats, substitutions, progression, or the LLM prompt/response.
---

# Training plan safety

A bad plan can injure someone. The app is not a medical device and must never behave like a coach that
invents things. These rules override convenience.

## Pipeline

```
UserProfile + Gym.equipment + history
        │
        ▼
Backend (Supabase Edge Function) ── LLM with JSON-schema output ──► PlanProposal (IDs only)
        │                                     (API keys only here)
        ▼
App: PlanValidator (Programming, pure)
   ├─ every exerciseID exists in ExerciseLibrary
   ├─ every exercise's required equipment ⊆ gym equipment (with quantities/weights)
   ├─ excluded by user limitations/injuries → reject
   ├─ volume per session/week within template limits
   ├─ loads clamped by ProgressionRules (max increase vs last logged; conservative default without history)
   └─ return mode: stricter caps and tests instead of 1RM
        │
   valid ──► WeekPlan          invalid ──► deterministic PlanBuilder fallback from templates
```

## Rules

1. **The LLM never writes exercises, loads or instructions as free text.** It returns IDs from the library and
   template slots (format AMRAP / EMOM / For Time / intervals, duration, rep schemes from allowed sets).
   Anything not in the schema is dropped.
2. **Deterministic code has the last word.** `PlanValidator` and `ProgressionRules` run on-device in
   `Programming` and can only make the plan safer (remove, substitute, reduce), never heavier.
3. **Deterministic fallback.** `PlanBuilder` must produce a valid week from templates alone, with no network.
   The app works if the LLM is down.
4. **Substitutions without LLM.** "Equipment busy/missing" uses `SubstitutionTable` (exercise → ranked
   alternatives with required equipment and stimulus tag). Pure lookup, tested for every library exercise:
   each one has at least one alternative needing only bodyweight or common equipment.
5. **Return-after-a-break mode.** Conservative starting loads, baseline tests instead of asking for 1RM,
   reduced volume for the first weeks, slower progression. Numbers are owned by the product owner and
   stored in `ReturnModeRules`; do not invent new values in code reviews or prompts. If a value is missing, ask.
6. **Limitations.** User-declared injuries/limitations map to excluded movement patterns; a plan that
   contains an excluded pattern is invalid, not "warned".
7. **Generation cadence.** Weekly and on gym change, not on every app open (cost control).
8. **Copy.** Plans show a short "not medical advice; stop if you feel pain" note in onboarding and settings.
   Do not write UI copy that promises results or diagnoses anything.
9. **Trademarks.** Formats may be described generically ("race simulation", "sled push"); no "CrossFit"/"HYROX"
   in brand, app name or icon. Ask before using either word in UI copy.
10. **Secrets.** No LLM keys or provider URLs with keys in the app binary. The app calls our backend only.

## Exercise library model (shape)

```swift
public struct Exercise: Identifiable, Codable, Sendable, Equatable {
  public typealias ID = Tagged<Self, String>       // stable slug, e.g. "sled-push"
  public let id: ID
  public let name: String
  public let category: TrainingCategory            // strength, metcon, engine
  public let patterns: Set<MovementPattern>        // squat, hinge, push, pull, carry, monostructural…
  public let requires: [EquipmentRequirement]      // kind + min quantity / load range
  public let level: Level                          // beginner…advanced
  public let loadable: Bool
}
```

## Tests that must exist

- Validator rejects unknown IDs, missing equipment, excluded patterns, over-volume.
- Progression clamp: table-driven over previous/proposed/no-history/return-mode.
- Every library exercise has ≥ 1 valid substitution; substitution never needs equipment the gym lacks.
- Fallback builder yields a valid week for each goal × days-per-week × minimal-gym fixture.
- Decoding: malformed or extra-field LLM JSON is rejected or stripped, never crashes.
