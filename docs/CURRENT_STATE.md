# HEUREKA — Current State (Living Snapshot)

> **Living Document**: Every completed pass must update this snapshot before handoff.
> - **Last Updated**: 2026-12-11
> - **Completed Pass**: **Pass 7 — Core Loop Completion & Living Window** ([Report](./PASS_7_CORE_LOOP_COMPLETION_REPORT.md))
> - **Next Active Pass**: **Pass 8 — Spatial & Productization Polish** (see [`ROADMAP.md`](./ROADMAP.md))

---

## 1. Executive Summary

HEUREKA is a Flutter mobile-first creativity game (**"Play First, Produce Later"**). Through Passes 0–7, the complete Stage 1 local core loop is live and verified: V2 spatial physics with safe-area chrome walls and Living Sliding Window evaporation, manifest-driven multi-pack Data Architecture v2, category-aware 2-tier collision synthesis, recursive Discovery Clouds (`Send to Sky` → Gen 2+ collisions), in-sheet Mutation evolution with Idea DNA lineage, Constellation detail/delete + `Hold — Keep` Saved Atoms orbit, on-device 60/25/15 taste tracking, and unified tactile/sound feedback — all with 0 strict lints and 59 passing tests.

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
│   │   ├── app_database.dart                           # Drift AppDatabase (schemaVersion = 3, lossless v1->v2->v3 + indexes)
│   │   ├── app_database.g.dart                         # Generated Drift code
│   │   └── tables/heureka_tables.dart                  # SavedAtoms, SavedDiscoveries (+index), DiscoveryLineages (+index), AppPreferences
│   ├── debug/startup_profile_probe.dart                # Compile-time opt-in startup timing probe
│   ├── errors/app_failure.dart                         # Typed AppFailure
│   ├── preferences/app_preferences_repository.dart     # Typed Drift-backed AppPreferencesRepository
│   └── providers/
│       ├── database_provider.dart                      # AppDatabase provider
│       └── preferences_provider.dart                   # AppPreferencesRepository provider
└── features/
    ├── universe/
    │   ├── domain/
    │   │   ├── entities/                               # idea_atom.dart, atom_edge.dart, discovery.dart, discovery_lineage.dart, universe_pack.dart, pack_manifest.dart
    │   │   ├── repositories/universe_repository.dart   # Manifest, multi-pack, graph & 2-tier discovery contract
    │   │   └── services/collision_grammar_resolver.dart # Category-aware Blueprint §10 2-tier collision resolver
    │   ├── data/
    │   │   ├── datasources/universe_asset_datasource.dart # Asset I/O + AppFailureCode.packRead
    │   │   ├── parsers/                                # json_validation_helpers.dart, pack_manifest_parser.dart, universe_pack_parser.dart
    │   │   └── repositories/universe_repository_impl.dart # In-flight dedup, path-keyed cache, O(1) indexes, 2-tier lookup
    │   └── presentation/
    │       ├── debug/interaction_profile_probe.dart    # Compile-time frame/simulation probe
    │       ├── pages/universe_page.dart                # Main Sky page + title + Constellation capsule
    │       ├── painters/universe_painter.dart          # Pure CustomPainter (5-lobe clouds, cached paths/labels)
    │       ├── providers/universe_provider.dart        # activePackIdProvider, packManifestProvider, universePackProvider, universeSessionProvider
    │       ├── simulation/                             # cloud_body.dart, interaction_tuning.dart, spatial_grid.dart, spatial_metrics.dart, universe_simulation.dart
    │       └── widgets/                                # universe_canvas.dart, universe_loading_shell.dart, universe_error_state.dart
    ├── discovery/
    │   └── presentation/widgets/discovery_sheet.dart   # Editorial bottom sheet on collision discovery
    └── constellation/
        ├── domain/repositories/constellation_repository.dart # Discoveries (CRUD + lineage chain) & SavedAtoms CRUD
        ├── data/repositories/constellation_repository_impl.dart # Transactional persistence, createdAt DESC, corrupt-JSON resilience
        └── presentation/                               # constellation_page.dart, constellation_provider.dart

tool/
├── generate_pack_v2.py                                 # Deterministic generator for v2 core, Nocturne theme, and 3-pack manifest
├── data_core_v2_mutations.py                           # 150 handcrafted bespoke mutations for pack_core_v2
├── data_theme_nocturne.py                              # Nocturne & Quiet Craft theme pack (24 atoms, 62 edges, 16 discoveries, 48 mutations)
└── visual_review.dart                                  # Screenshot/visual review entry point

assets/data/
├── pack_manifest.json                                  # 3-pack manifest (default: pack_core_v2)
├── universe_pack_v2.json                               # Core v2 pack (80 atoms, 235 edges, 50 discoveries, 150 bespoke mutations)
├── pack_theme_nocturne.json                            # Theme pack #1 (24 atoms, 62 edges, 16 discoveries, 48 bespoke mutations)
└── universe_pack_v1.json                               # Preserved legacy v1 pack (36 atoms, 77 edges, 19 discoveries)
```

---

## 3. Verified Architectural Invariants (Do Not Break)

1. **Zero-Lint Strictness**: `flutter analyze --fatal-infos --fatal-warnings` must pass with 0 issues under `strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_dynamic_calls`, and `unawaited_futures`.
2. **State Separation**: `UniverseSessionController` (Riverpod) owns logical state only; `UniverseSimulation` owns per-frame physics. Zero Riverpod emissions per frame.
3. **Pure Painter**: `UniversePainter.paint()` never mutates bodies, never advances timers, never reads Riverpod/repositories, and uses zero per-path blur filters.
4. **Intentional Collision + 2-Tier Resolution**: Passive clouds never fuse; `findDiscovery` checks Tier-1 curated first, then category-aware Tier-2 Blueprint §10 synthesis, returning `null` for unconnected same-layer pairs.
5. **Local-First Drift v3**: Indexed `SavedDiscoveries` (`createdAt DESC`) + `DiscoveryLineages` + `SavedAtoms` + `AppPreferences`, with verified lossless `v1→v3` and `v2→v3` upgrades and corrupt-JSON resilience.

---

## 4. Current Dataset & Test Baseline

- **Manifest**: `assets/data/pack_manifest.json` (`5ead71158103bec0eaa39e69e1f974585b25d9a0c1d39903d2bfe8ee92f7761a`)
- **Core v2 (`pack_core_v2`)**: `35377d0ffdedf532ec11d95e2740fd2702733a793c67cbe11a9dd2335f8aad05` — `80` atoms, `236` edges, `50` curated discoveries (`150` bespoke mutations)
- **Theme #1 (`pack_theme_nocturne`)**: `45115f50aa3edbbce683b1966a12b7a55e07b784474a05c276adab5865edfc5e` — `24` atoms, `64` edges, `16` curated discoveries (`48` bespoke mutations)
- **Legacy v1 (`pack_core_01`)**: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159` *(byte-identical)*
- **Automated Tests (`54` total across 7 suites, 100% passing)**:
  - `test/collision_grammar_resolver_test.dart` — category-aware Tier 1/2 unit tests + **exhaustive 3,160-pair core v2 matrix**
  - `test/data_validation_test.dart` — v1 hygiene + 3-pack manifest + v2 core & Nocturne editorial/bespoke mutation checks
  - `test/repository_test.dart` — 3-pack manifest, `loadPackById`, multi-pack switching, **concurrent in-flight deduplication**, malformed & future-schema rejection
  - `test/constellation_repository_test.dart` — Drift v3 round-trip, `createdAt DESC` order, `getDiscoveryById`, `SavedAtoms` CRUD, `AppPreferences`, corrupt-JSON resilience, lossless `v1→v3` & `v2→v3` upgrades with index checks
  - `test/controller_test.dart` — session state, weighted expansion, collision resolution
  - `test/simulation_test.dart` — V2 spatial engine + **40 unique simultaneous v2 atoms** stability/budget proof
  - `test/widget_test.dart` — full vertical slice against live v2 manifest/pack

---

## 5. Known Limitations & Deferred Technical Debt

| Item | Impact | Planned Pass |
| :--- | :--- | :--- |
| Long English labels (e.g., `On-device Voice`) sit tight against cloud edges | Minor visual clipping on long labels | **Pass 8** (Spatial & Productization) |
| Full-sleep scene still emits `notifyListeners()` while ambient field runs | Idle battery/raster overhead | **Pass 8** (Spatial & Productization) |
| Launcher icon / native splash source PNGs in `pubspec.yaml` are missing | Blocks release packaging | **Pass 8** (Spatial & Productization) |
| `/settings` (pack switcher for `pack_core_v2` / `pack_theme_nocturne`, haptics/sound toggles, reset sky) is placeholder | `AppPreferences` & `activePackIdProvider` ready for UI wiring | **Pass 8** (Spatial & Productization) |
| `/forge/:discoveryId` is an honest `PlaceholderPage` stub | Deferred by design until Stage 5 | **Pass 11** (Forge / MAKE IT) |

---

## 6. Quick Handoff Verification Commands

```bash
flutter pub get
dart run build_runner build
dart format .
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter build ios --simulator --debug
```
