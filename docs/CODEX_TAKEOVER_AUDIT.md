# HEUREKA Codex Takeover Audit

Date: 2026-08-08

Scope: repository verification and Git baseline establishment only. No product features were added.

## Takeover verdict

The project builds cleanly enough for static analysis and its existing 22 tests pass, but the reported Fourth-Pass state is only partially verified. The repository contains a functional Flutter vertical-slice skeleton, while traversal indexing, migration safety, persistence integration testing, intentional-collision semantics, and end-to-end coverage are incomplete. Previous claims of 80 atoms, 150 edges, and 30 discoveries do not match the current bundled pack.

## Current architecture

- Flutter/Material 3 application using Riverpod, go_router, Drift, one primary `CustomPainter`, and a Ticker-driven custom simulation.
- Product state is held by `UniverseSessionController`; per-frame positions and velocities remain in `UniverseSimulation`.
- Universe and Constellation routes are implemented. Settings and Forge routes are explicit placeholders.
- Presentation depends on the `ConstellationRepository` domain interface; Drift tables remain in the data/core layers.
- Only `README.md` and two generated review dumps existed as project documentation before this audit. The README is still the default Flutter template.

## Fourth-Pass claim verification

### Verified

- `AtomEdge` has explicit `directed` and `bidirectional` directionality.
- The bundled dataset has no self edges, duplicate unordered edge pairs, duplicate discovery pairs, or missing atom references.
- `UniversePainter.paint` reads simulation state without mutating bodies, advancing animations, scheduling work, reading Riverpod, or calling repositories.
- Spawn and removal progress are advanced using `dt` in `UniverseSimulation`.
- Pair collision iteration uses unique `i` / `j = i + 1` pairs, and dragged bodies remain in collision detection.
- A passive pair with neither dragging nor recent release cannot trigger a collision callback.
- Recently released bodies can trigger collision handling, and cooldown prevents immediate repetition.
- Controller state participates in the real widget flow: initial and expanded IDs are written, removals are synchronized, and resolved discoveries set `currentDiscovery` before UI presentation.
- Discovery persistence stores and reconstructs atom IDs, title, pitch, rationale, tags, forms, novelty, and feasibility through JSON-safe list fields.
- Repository interfaces are in domain folders; presentation code imports no Drift table classes.
- Loading paints the Sky background before bundled data resolves.
- Prohibited Flame, Forge2D, `google_generative_ai`, Glassmorphism, and Vibration package references were absent. Flutter `HapticFeedback` is used directly.

### Failed or incomplete

- No traversal index is built by `UniverseRepositoryImpl`. The canvas scans every edge during taps and every Ticker tick. Edge weights are parsed but unused.
- Duplicate/invalid relations are rejected only by tests against the current JSON, not by repository parsing. Runtime malformed data produces untyped exceptions.
- `UniverseSimulation.syncState` is an empty/dead method despite claiming controller synchronization.
- `activeEdgePairs` is not rebuilt during normal add/tap flow, so semantic connection lines are not reliably populated.
- Collision intent does not check relative speed or direction. Any sufficient overlap while dragging/recently released triggers. Cooldown is body-wide rather than pair-specific.
- Damping is applied once per frame (`velocity *= 0.95`) rather than using delta time, so behavior varies with refresh rate.
- Flick tests cover a high-speed edge case, but the implementation and tests do not establish robust edge-directed intent across actual canvas sizes.
- Drag positions are not bounded until release. Very small canvases can produce invalid upper/lower clamp geometry because fixed radius/padding can exceed dimensions.
- Controller integration is partial: `selectedAtomId` is never set, tap expansion logic lives in the widget, and saving closes the sheet without clearing `currentDiscovery`.
- `schemaVersion` is 2, but `onUpgrade` performs no migration. There is no schema-v1 fixture or migration test, so existing v1 databases may be unusable if the schema changed.
- No Drift repository test exists. Complete round-trip, file reopen persistence, and migration are unverified.
- Discovery has no persisted/domain `createdAt`, despite the table having it.
- Loading UI is a generic centered spinner, not a branded shell. Universe and Constellation errors render raw exception strings.
- The widget test is a startup smoke test only; it does not exercise tap, expansion, drag, collision, DiscoverySheet, save, Constellation display, or restart persistence.
- No profile-mode or real-device performance evidence exists.
- Launcher/splash configuration references three missing image files.

## Dataset audit

- Atoms: 36
- Stored edges: 77 (42 directed, 35 bidirectional)
- Effective traversals: 112 (directed = 1, bidirectional = 2)
- Discoveries: 19
- Unique atom novelty values: 10
- Unique edge weights: 45
- Unique discovery novelty values: 16
- Unique discovery feasibility values: 18

The reviewed labels and discoveries are generally specific rather than numbered filler, and discovery titles do not merely concatenate the two labels. Scores and weights are not uniform. However, all 36 atoms use the generic source name `HEUREKA Curated` and have no source URL, so source metadata has little evidentiary value. Semantic defensibility of every edge was not manually proven in this pass.

## Test coverage assessment

`flutter test` passed 22 tests.

- `data_validation_test.dart` (10): proves current-file counts, ID/reference integrity, minimal text/tag presence, directionality/weight ranges, unordered edge-pair uniqueness, and score variance. It does not validate atom novelty bounds, self edges explicitly, duplicate discovery pairs, required source quality, related-atom references, semantic edge correctness, or runtime parser rejection.
- `repository_test.dart` (2): proves bundled parsing/caching and pair-order-independent lookup for one known discovery. It does not prove traversal indexes, malformed-data failures, all discovery pairs, or Drift persistence.
- `controller_test.dart` (4): proves basic set add/remove and discovery set/clear operations in isolation. It does not prove tap expansion, related-only selection, simulation synchronization, collision resolution, or save flow.
- `simulation_test.dart` (5): proves indexing after add, one boundary bounce, delta-time removal completion, one high-speed flick case, and immediate cooldown suppression. It does not directly test passive non-trigger, dragging collision, recent-release expiry, relative-motion intent, pair-specific cooldown, spawn timing, frame-rate invariance, or multiple canvas sizes.
- `widget_test.dart` (1): proves startup reaches `UniverseCanvas` and stops showing the loader without crashing. It is not a meaningful vertical-slice test.

Missing requested coverage: Drift round-trip, database reopen, migration, controller-driven expansion/collision, Constellation save/display, and the complete playable vertical slice.

## Dependency assessment

### Used now

- `flutter`, `go_router`, `flutter_riverpod`, `drift`, `drift_flutter`, `equatable`

### Generated-code/tooling requirement

- `flutter_localizations` is SDK infrastructure but has no current application import.
- `build_runner`, `drift_dev`, `flutter_lints`, `flutter_test`
- `flutter_launcher_icons` and `flutter_native_splash` configure asset tooling, but their configured source images are missing.

### Unused or speculative

- Direct: `cupertino_icons`, `collection`
- Dev: `integration_test`, `mocktail`, `fake_async`

No dependency was removed during this audit.

## Baseline command results

- `flutter pub get`: succeeded; 28 newer incompatible package versions were reported.
- `dart run build_runner build --delete-conflicting-outputs`: generation succeeded and wrote 46 outputs; build_runner warned that this option has been removed and was ignored.
- `flutter analyze`: no issues found (2.7s).
- `flutter test`: 22 tests passed.
- `flutter pub deps --style=compact`: succeeded.

## Debt by severity

### P0

- Empty v1-to-v2 migration with no migration proof creates a credible existing-user database failure/data-access risk. Exact impact cannot be resolved without the missing v1 schema history.

### P1

- No Drift round-trip/reopen/migration tests; restart persistence is claimed but unproven.
- Collision intent is overlap-plus-activity, not relative-motion intent; body-wide cooldown is not the required pair cooldown.
- No repository traversal index; per-frame/tap edge scans contradict the claimed architecture.
- Dead `syncState`, widget-owned product logic, and uncleared discovery state can diverge logical and simulation/UI state.
- No end-to-end test proves the core loop. The existing widget test is mislabeled as a vertical slice.
- Raw/untyped loading and database failures cross into presentation.

### P2

- Frame-dependent damping and unmeasured Painter allocations/performance.
- Semantic edge line index is not kept current.
- Fixed boundary padding is unsafe for sufficiently small canvases; drag is unbounded until release.
- Generic source metadata and incomplete automated data validation.
- Unused/speculative dependencies and missing launcher/splash inputs.
- Default README and missing canonical architecture/history documents in the repository.

### P3

- Generic loading spinner and raw error copy do not meet the branded Sky-shell target.
- Settings and Forge remain honest but bare placeholders.

## Git baseline status

The baseline process excludes Flutter/Dart build outputs, IDE metadata, platform-local files/secrets, Pods/ephemeral content, and two local generated review dumps. A filename/pattern scan found no API keys, private keys, tokens, or credential files eligible for staging. Platform source/configuration and legitimate bundled assets remain trackable.

Final initialization, staged-file inspection, and baseline commit status are recorded by the Git history accompanying this report.

## Known unverified runtime behavior

- No simulator/real-device manual interaction was performed.
- Save persistence across an app process restart was not verified.
- Existing schema-v1 upgrade behavior was not reproduced.
- 12/24/40-cloud profile performance and rebuild/repaint rates were not measured.
- Visual interaction quality and actual haptic behavior were not assessed.

## Recommended next pass

Run a focused Core Integrity pass before visual polish: recover/document the v1 schema and implement a tested migration; add an injectable Drift connection and file-reopen repository tests; create repository-owned validated traversal/discovery indexes; then tighten collision intent and pair cooldown with focused simulation tests. Finish by adding one genuine widget/integration vertical-slice test covering expansion, discovery, save, and Constellation display. Do not add backend or AI work.
