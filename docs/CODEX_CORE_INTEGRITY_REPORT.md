# HEUREKA Core Integrity Report

## Review manifest

- Pass: Core Integrity
- Task: Harden graph traversal, persistence, logical/physical synchronization, collision semantics, and vertical-slice proof
- Base commit: `d5e5219 chore: establish HEUREKA audited baseline`
- Architecture areas touched: database, repositories, logical session state, simulation, canvas wiring, Discovery lifecycle, tests
- Data schema changed: No
- DB schema changed: No
- Dependencies changed: No
- Dataset changed: No
- Manual device verification: Not performed

## Outcome

The existing local core loop now has automated evidence for weighted/directional graph traversal, runtime pack validation, intentional collision mechanics, pair-specific cooldown, logical-to-physical membership synchronization, complete Discovery persistence across database reopening, historical v1-to-v2 compatibility, and an application-level path from exploration through Constellation display.

This pass did not add product features or visual polish.

## Database and migration

The archived generated schema in `heureka_full_review.txt` establishes the historical v1 layout.

### v1 SavedAtoms

- `id` TEXT primary key
- `label` TEXT
- `summary` TEXT
- `category` TEXT
- `rarity` TEXT

### v1 SavedDiscoveries

- `id` TEXT primary key
- `atom_ids_json` TEXT
- `title` TEXT
- `pitch` TEXT
- `why_it_works` TEXT
- `tags_json` TEXT
- `possible_forms_json` TEXT
- `novelty_score` REAL
- `feasibility_score` REAL
- `created_at` INTEGER with current-time default

The committed v2 schema has the same tables, columns, names, types, defaults, and JSON serialization. Version 2 was a metadata-only version bump. The deterministic migration is therefore an explicitly documented no-op that preserves all rows. A test creates the archived v1 schema, inserts a complete discovery, opens it through v2, verifies `user_version = 2`, and verifies entity equality.

`AppDatabase.forTesting(QueryExecutor)` now supports in-memory and file-backed Drift databases without changing repository behavior. Production continues to use `driftDatabase(name: 'heureka_db')`.

`createdAt` remains database metadata. It is not currently part of the Discovery domain entity and is not presented as persisted product content.

## Graph and pack integrity

`UniverseRepositoryImpl` now builds these indexes once during load:

- atom by ID
- outgoing edges by atom ID
- traversable weighted neighbors by atom ID
- discovery by normalized atom pair

Directionality determines whether reverse traversal is indexed. Weight orders expansion candidates. Visible semantic relation pairs are resolved outside the Ticker and Painter.

Runtime loading now rejects typed invalid-pack failures for malformed structure, duplicate atom IDs, invalid related references, self edges, invalid weights/scores, missing edge references, invalid enum values, duplicate normalized relations, duplicate Discovery IDs/pairs, and invalid Discovery references.

Presentation receives `AppFailure` messages rather than raw parser exceptions. Database repository failures are also wrapped as typed `AppFailure` values.

## Logical and physical state

- Tap gestures now send an atom ID intent to `UniverseSessionController`.
- The controller sets `selectedAtomId`, asks the repository for strongest valid neighbors, and updates logical visibility.
- Canvas observes logical membership deltas and creates/removes physical bodies.
- Visible semantic relations are resolved by the repository and supplied to the simulation; Painter only reads the resulting body-pair set.
- The empty `UniverseSimulation.syncState` method was removed.
- Physical removals continue to update logical membership.
- Collision resolution now occurs through the controller and sets `currentDiscovery`.
- Modal close, successful save, and external dismissal clear `currentDiscovery`.
- A modal-open guard and state transition check prevent duplicate sheet presentation.

## Simulation integrity

- Collision intent uses overlap plus drag/recent-release activity plus projected closing speed along the center normal.
- Holding a dragged body motionless over another body does not fuse.
- Separating motion does not fuse.
- Cooldown is keyed by unordered body pair, so A+B does not block A+C.
- Expired pair cooldowns are removed.
- Damping uses exponential delta-time scaling and is tested at 60 Hz versus 120 Hz.
- Drag positions and integrated positions are constrained safely on tiny, phone-sized, and tablet-sized canvases.
- Active relation pairs rebuild after membership changes and are tested.
- Spawn and removal progression remain simulation-owned and delta-time based.

## Test evidence

Final result: 34 tests passed.

New or materially expanded proof includes:

- complete Discovery in-memory round trip
- same-file database close/reopen persistence
- archived schema-v1 fixture migration to v2
- weighted and directional neighbor traversal
- visible relation index resolution
- typed runtime malformed-pack rejection
- controller selection and related-only expansion
- controller collision-to-Discovery state
- passive/held overlap rejection
- closing collision acceptance and separating collision rejection
- recent-release expiry
- pair cooldown isolation
- delta-time damping consistency
- multi-size bounds
- active relation updates
- real application wiring: bundled pack, canvas tap, logical expansion, real Discovery content, real Drift save, navigation, and saved Constellation display

Physical drag-to-collision remains covered at deterministic simulation level rather than by a brittle widget gesture chain.

## Verification

- `dart format .`: 34 files checked; clean on final run
- `flutter pub get`: succeeded
- `dart run build_runner build`: succeeded
- `flutter analyze`: no issues found
- `flutter test`: 34 tests passed
- Prohibited legacy dependency/reference scan: no Flame, Forge2D, `google_generative_ai`, Glassmorphism, or package Vibration references

## Dataset

- Path: `assets/data/universe_pack_v1.json`
- SHA-256: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`
- Atoms: 36
- Stored edges: 77
- Discoveries: 19

The dataset was unchanged.

## Known limitations and unverified items

- No simulator or real-device manual run was performed in this pass.
- Production-process restart persistence is inferred from the same-file close/reopen test, not manually observed in the app.
- Profile performance at 12/24/40 clouds remains unmeasured.
- Collision thresholds are technically deterministic but still require Interaction Polish on a real device for feel.
- Pack validation currently prohibits multiple semantic relations for the same unordered atom pair. This matches the current data policy but should be revisited if a future pack intentionally supports multi-relational pairs.
- Launcher/splash source assets remain missing and were outside this pass.
- Formatting the previously unformatted baseline produced mechanical changes in several touched and adjacent Dart files; no behavior was intentionally changed in those formatting-only files.

## Next recommended pass

Proceed to Interaction Polish only after review acceptance. Tune movement, drag/release momentum, collision thresholds, fusion feedback, spawn/removal timing, and haptics on a real device while preserving the now-tested state and persistence boundaries.
