---
name: offline-first-persistence
description: Offline-first storage rules for the Rondello iOS app - workout log drafts with autosave, never losing user data, local database behind dependency clients, schema migrations, and later sync to Supabase. Use when touching the workout journal, drafts, history/PRs, gyms storage, migrations, sync, or choosing persistence APIs.
---

# Offline-first persistence

"Never lose a logged set" is a product promise: data loss, logouts and blank screens are the top complaints
about competitor apps. Treat every write path of the workout log as safety-critical code.

## Engine choice (open decision)

`docs/Project context.md` lists **SwiftData or GRDB** as candidates. Point-Free's `SQLiteData` (built on GRDB,
with `@FetchAll`/`@FetchOne` property wrappers that work in `@Observable` models and optional CloudKit sync) fits
this codebase's style and gives explicit, testable migrations. Until the owner records a decision:
- features talk **only** to client interfaces (`WorkoutLogClient`, `GymClient`), never to `ModelContext`,
  `@Query`, GRDB or SQLiteData types;
- the engine lives only in `*ClientLive` targets.
Then switching engines costs one target. If you are asked to pick, present the trade-off and suggest
recording the decision in the decision log.

## Invariants

1. **Local first.** Every user write goes to the local DB before anything else. The network is a
   background sync, never on the critical path of logging.
2. **Drafts autosave.** An in-progress workout is a `WorkoutDraft` persisted on every change, debounced
   ≤ 1 s via `\.continuousClock`, and flushed immediately on `scenePhase` → `.inactive`/`.background`.
3. **Resume.** On launch, if an unfinished draft exists, offer to resume it. Never discard a draft silently.
4. **Writes are atomic.** Finishing a workout (draft → logged workout + PR updates) is one transaction.
5. **No destructive migrations.** Until the first release there is one migration, `v1`, edited in place
   (delete the app after a schema change). From the first release on, migrations are additive and versioned; each one has a test that opens a
   fixture DB from the previous version and asserts no rows were lost.
6. **Deletion is explicit.** User-initiated deletes are soft deletes (`deletedAt`) first, purged later;
   sync never hard-deletes local rows that haven't been confirmed on the server.
7. **Errors are visible but non-blocking.** A failed save keeps the data in memory, shows a non-modal
   error and retries; the UI never claims "saved" before the write commits.
8. **Sync (later).** Each row has `id` (UUID, client-generated via `\.uuid`), `updatedAt`, `deletedAt`,
   `syncState`. Conflict policy: last-writer-wins per row for gyms; append-only for logged sets.
9. **Privacy.** Health-derived data (phase 2+) is special-category data under GDPR: separate tables, explicit
   consent flag, excluded from analytics. Gym photos are never persisted; only the equipment list is.

## WorkoutLogClient shape

```swift
@DependencyClient
public struct WorkoutLogClient: Sendable {
  public var currentDraft: @Sendable () async throws -> WorkoutDraft?
  public var saveDraft: @Sendable (_ draft: WorkoutDraft) async throws -> Void
  public var discardDraft: @Sendable (_ id: WorkoutDraft.ID) async throws -> Void
  public var finish: @Sendable (_ draft: WorkoutDraft) async throws -> LoggedWorkout   // atomic
  public var history: @Sendable (_ exercise: Exercise.ID) async throws -> [LoggedSet]
  public var personalRecords: @Sendable () async throws -> [PersonalRecord]
}
```

## Autosave in a view model

```swift
@ObservationIgnored @Dependency(\.continuousClock) var clock
@ObservationIgnored @Dependency(\.workoutLogClient) var log
private var saveTask: Task<Void, Never>?

func setLogged(_ set: SetEntry) {
  draft.sets[id: set.id] = set
  scheduleSave()
}

private func scheduleSave() {
  saveTask?.cancel()
  saveTask = Task { [draft] in
    try? await clock.sleep(for: .milliseconds(800))
    guard !Task.isCancelled else { return }
    await persist(draft)
  }
}

func scenePhaseChanged(to phase: ScenePhase) async {
  if phase != .active { saveTask?.cancel(); await persist(draft) }
}
```

Required tests: change → advance `TestClock` → `saveDraft` called with the latest draft; failing `saveDraft`
keeps the draft in memory and surfaces an error state; background flush saves without waiting for the debounce.
