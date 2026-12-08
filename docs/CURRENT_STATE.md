# HEUREKA — Current State (Living Snapshot)

> **Living Document**: Every completed pass must update this snapshot before handoff.
> - **Last Updated**: 2026-12-08
> - **Latest Code Commit**: `61239b5` (`feat: introduce HEUREKA spatial engine v2`)
> - **Completed Pass**: Pass 5 — Physics / Spatial Engine V2
> - **Next Active Pass**: **Pass 6 — Data Architecture v2** (see [`ROADMAP.md`](./ROADMAP.md))

---

## 1. Executive Summary

HEUREKA is a Flutter mobile-first creativity game (**"Play First, Produce Later"**). Through Passes 0–5, the application's core architecture, spatial physics engine, visual identity, persistence foundation, and automated verification suite have been built and verified on real iPad hardware and iOS Simulator.

- **What is solid (85–90%)**: Clean Architecture boundaries, Riverpod↔Simulation separation, pure `CustomPainter` rendering, V2 distributed semantic spatial engine (`1/120s` fixed step, `SpatialGrid`, BFS cluster anchors, Sleep/Wake), editorial Sky visual system, Drift v1→v2 persistence, 42 automated tests, sub-4ms iPad raster times.
- **What is still thin / unbuilt (Next Passes)**: Bundled dataset density is still small (`36 atoms / 77 edges / 19 discoveries`, ~3% collision hit rate on arbitrary pairs); Mutation & Idea DNA lineage do not exist yet; Constellation lacks detail/delete views; `Hold — Keep`, minimal sound layer, Settings, and Forge (`MAKE IT`) are not yet built.

---

## 2. Codebase Map

```text
lib/
├── main.dart                                           # App entry, StartupProfileProbe, ProviderScope
├── app/
│   ├── router/
│   │   ├── app_router.dart                             # go_router: /universe, /constellation, /settings (placeholder), /forge/:discoveryId (placeholder)
│   │   └── app_routes.dart                             # Route path constants
│   └── theme/
│       └── universe_theme.dart                         # HeurekaTokens & UniverseThemeData.sky
├── core/
│   ├── database/
│   │   ├── app_database.dart                           # Drift AppDatabase (schemaVersion = 2, v1->v2 migration)
│   │   ├── app_database.g.dart                         # Generated Drift code
│   │   └── tables/heureka_tables.dart                  # SavedAtoms, SavedDiscoveries
│   ├── debug/startup_profile_probe.dart                # Compile-time opt-in startup timing probe
│   ├── errors/app_failure.dart                         # Typed AppFailure (database, invalidPack, etc.)
│   └── providers/database_provider.dart                # Riverpod provider for AppDatabase
└── features/
    ├── universe/
    │   ├── domain/
    │   │   ├── entities/                               # idea_atom.dart, atom_edge.dart, discovery.dart, universe_pack.dart
    │   │   └── repositories/universe_repository.dart   # Domain contract
    │   ├── data/
    │   │   └── repositories/universe_repository_impl.dart # JSON parsing, runtime validation, O(1) indexes
    │   └── presentation/
    │       ├── debug/interaction_profile_probe.dart    # Compile-time frame/simulation probe
    │       ├── pages/universe_page.dart                # Main Sky page + title + Constellation capsule
    │       ├── painters/universe_painter.dart          # Pure CustomPainter (5-lobe procedural clouds, cached paths/labels)
    │       ├── providers/universe_provider.dart        # universePackProvider, universeSessionProvider (UniverseSessionController)
    │       ├── simulation/
    │       │   ├── cloud_body.dart                     # Physical body state (pos, vel, radius, spawn/removal/sleep)
    │       │   ├── interaction_tuning.dart             # Centralized physics & interaction constants
    │       │   ├── spatial_grid.dart                   # 220px cell spatial hash + Halton Poisson-like initial placement
    │       │   ├── spatial_metrics.dart                # Quantitative layout quality metrics
    │       │   └── universe_simulation.dart            # V2 spatial engine (1/120s fixed step, BFS anchors, collision intent)
    │       └── widgets/
    │           ├── universe_canvas.dart                # Ticker, gestures, logical<->physical membership sync
    │           ├── universe_loading_shell.dart         # Branded Sky loading shell
    │           └── universe_error_state.dart           # Friendly retry state
    ├── discovery/
    │   └── presentation/widgets/discovery_sheet.dart   # Editorial bottom sheet on collision discovery
    └── constellation/
        ├── domain/repositories/constellation_repository.dart
        ├── data/repositories/constellation_repository_impl.dart
        └── presentation/
            ├── pages/constellation_page.dart           # Saved discoveries editorial list + error/empty states
            └── providers/constellation_provider.dart

tool/
└── visual_review.dart                                  # Screenshot/visual review entry point

assets/
└── data/universe_pack_v1.json                          # Current bundled pack (v1.0.0)
```

---

## 3. Verified Architectural Invariants (Do Not Break)

1. **State Separation**:
   - `UniverseSessionController` (Riverpod) owns logical state only: loaded pack, `visibleAtomIds`, `selectedAtomId`, `currentDiscovery`, `sessionSeed`.
   - `UniverseSimulation` (ChangeNotifier) owns all per-frame physical state: `position`, `velocity`, `radius`, `spawnProgress`, `removalProgress`, pulse timers, sleep state.
   - Zero Riverpod emissions per animation frame.
2. **Pure Painter**:
   - `UniversePainter.paint()` never mutates `CloudBody`, never advances timers, never reads Riverpod or repositories, and never uses per-path blur filters (preserving 2–4ms raster times at 36 clouds).
3. **Intentional Collision Semantics**:
   - Passive floating bodies never trigger discoveries.
   - Requires dragging or recent release (`0.8s`), overlap ratio `>= 0.18`, approaching relative speed above threshold, and expired pair-specific cooldown.
   - Successful discovery waits `240ms` (`fusionDuration`) before opening `DiscoverySheet`.
4. **Spatial Engine V2 Mechanics**:
   - No global center pull; active atoms group via deterministic bounded BFS into viewport-distributed anchors.
   - Semantic attraction is degree-normalized (`1 / sqrt(degreeA * degreeB)`), preventing hub gravity wells.
   - `SpatialGrid` (220px cells) provides local candidate pairs and density queries.
   - Fixed physics step (`1/120s`, clamped accumulator) guarantees refresh-rate invariance (60Hz / 120Hz).
5. **Local-First Persistence**:
   - Drift `AppDatabase` is at `schemaVersion = 2` (`SavedAtoms`, `SavedDiscoveries`).
   - v1 schema provenance is documented in `heureka_full_review.txt` (kept in repo as historical schema evidence; do not delete without migrating schema test fixtures).
   - Every future schema bump requires deterministic upgrade tests proving zero data loss from prior versions.

---

## 4. Current Dataset & Test Baseline

- **Bundled Pack**: `assets/data/universe_pack_v1.json`
  - **SHA-256**: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159`
  - **Contents**: `36` Idea Atoms, `77` Atom Edges (42 directed, 35 bidirectional), `19` curated Discoveries
  - **Generator script**: `generate_pack.py` (root)
- **Automated Tests (`42` total across 6 files)**:
  - `test/data_validation_test.dart` — pack semantic hygiene, ID/reference integrity, score variance
  - `test/repository_test.dart` — O(1) indexing, directional traversal, discovery lookup, malformed pack rejection
  - `test/constellation_repository_test.dart` — Drift round-trip, close/reopen persistence, v1→v2 upgrade
  - `test/controller_test.dart` — logical session state, tap expansion, collision resolution
  - `test/simulation_test.dart` — spatial grid, collision intent/cooldown, flick removal, V2 anchor dispersion, sleep/wake, frame-rate invariance
  - `test/widget_test.dart` — end-to-end vertical slice (launch → tap expand → collision → discovery sheet → save → Constellation)
- **Latest Runtime Verification**:
  - Built & launched on **iPhone 16 Pro (iOS 18.6) Simulator** (`build/ios/iphonesimulator/Runner.app`, `com.heureka.heureka`) on 2026-12-08.

---

## 5. Known Limitations & Deferred Technical Debt

Track these honestly so later passes resolve each in its proper scope:

| Item | Impact | Planned Pass |
| :--- | :--- | :--- |
| Low collision hit density (`19` pairs out of `630` possible pairs = ~3%) | Most user collisions fail | **Pass 6** (Data Architecture v2) |
| Single hardcoded JSON pack, no multi-pack manifest or schema versioning | Blocks theme packs / daily packs / Stage 2 | **Pass 6** (Data Architecture v2) |
| No Mutation (`Mutate`) or Idea DNA lineage schema/persistence | Core loop feels one-shot | **Pass 6** (schema/DB v3) + **Pass 7** (UI) |
| Constellation cards are read-only list tiles (no detail sheet, no delete) | Saved ideas cannot be revisited deeply | **Pass 7** (Core Loop Completion) |
| No `Hold — Keep` long-press gesture for saving atoms | Partial Blueprint §7.4 | **Pass 7** (Core Loop Completion) |
| No minimal sound layer (Blueprint §24) | Haptics only, no audio resonance | **Pass 7** (Core Loop Completion) |
| Top/bottom chrome safe insets are applied to placement/anchors, not physics walls (`_applyBounds`) | Dragged/drifted clouds can brush top title or bottom button | **Pass 8** (Spatial & Productization) |
| Long English labels (e.g., `On-device Voice`) can sit tight against cloud edges | Minor visual clipping on long 2-word labels | **Pass 8** (Spatial & Productization) |
| Full-sleep scene still calls `notifyListeners()` every tick while ambient field is active | Idle battery/raster overhead | **Pass 8** (Spatial & Productization) |
| Launcher icon / native splash source PNGs referenced in `pubspec.yaml` are missing | Blocks release packaging | **Pass 8** (Spatial & Productization) |
| `/settings` and `/forge/:discoveryId` are honest `PlaceholderPage` stubs | Deferred by design | **Pass 8** (Settings) / **Pass 11** (Forge) |

---

## 6. Quick Handoff Verification Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build ios --simulator --debug
```
