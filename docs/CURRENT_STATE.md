# HEUREKA — Current State (Living Snapshot)

> **Living Document**: Every completed pass must update this snapshot before handoff.
> - **Last Updated**: 2026-12-14
> - **Completed Pass**: **Pass 8 — Spatial & Productization Polish** ([Report](./PASS_8_PRODUCTIZATION_POLISH_REPORT.md)) — **Stage 1 Local MVP Complete**
> - **Next Active Pass**: **Pass 9 — Stage 2 Living World (Remote Pack Sync & Infinite Atom Refinery)** (see [`ROADMAP.md`](./ROADMAP.md))

---

## 1. Executive Summary

HEUREKA is a Flutter mobile-first creativity game (**"Play First, Produce Later"**). Through Passes 0–8, **Stage 1 (Thought Playground — Local MVP)** is complete and release-polished: V2 spatial physics with safe-area chrome walls, wide-label horizontal bounds, idle repaint conservation, and Living Sliding Window evaporation; manifest-driven multi-pack Data Architecture v2 with live pack switching (`pack_core_v2` ↔ `pack_theme_nocturne`); category-aware 2-tier collision synthesis + recursive Discovery Clouds (`Send to Sky` → Gen 2+ collisions); in-sheet Mutation evolution with Idea DNA lineage; Constellation detail/delete + `Hold — Keep` Saved Atoms orbit; editorial Settings page; branded Sky app icons & native splash screens; and 0 strict lints, 62 passing unit/widget tests, plus a live iOS Simulator end-to-end interactive QA suite.

---

## 2. Codebase Map

```text
lib/
├── main.dart                                           # App entry, StartupProfileProbe, Stateful HeurekaApp owning GoRouter
├── app/
│   ├── router/
│   │   ├── app_router.dart                             # createAppRouter(): /universe, /constellation, /settings, /forge/:discoveryId (placeholder)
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
│   ├── services/feedback_service.dart                  # Unified non-blocking haptics + system sound feedback service
│   └── providers/
│       ├── database_provider.dart                      # AppDatabase provider
│       ├── feedback_provider.dart                      # FeedbackService provider
│       └── preferences_provider.dart                   # AppPreferencesRepository provider
└── features/
    ├── universe/
    │   ├── domain/
    │   │   ├── entities/                               # idea_atom.dart, atom_edge.dart, discovery.dart, discovery_lineage.dart, universe_pack.dart, pack_manifest.dart
    │   │   ├── repositories/universe_repository.dart   # Manifest, multi-pack, graph & 2-tier discovery contract
    │   │   └── services/
    │   │       ├── collision_grammar_resolver.dart     # Category-aware Blueprint §10 2-tier & recursive Gen 2+ resolver
    │   │       └── taste_profile_tracker.dart          # On-device 60/25/15 balanced topic selection tracker
    │   ├── data/
    │   │   ├── datasources/universe_asset_datasource.dart # Asset I/O + AppFailureCode.packRead
    │   │   ├── parsers/                                # json_validation_helpers.dart, pack_manifest_parser.dart, universe_pack_parser.dart
    │   │   └── repositories/universe_repository_impl.dart # In-flight dedup, path-keyed cache, O(1) indexes, 2-tier lookup
    │   └── presentation/
    │       ├── debug/interaction_profile_probe.dart    # Compile-time frame/simulation probe
    │       ├── pages/universe_page.dart                # Main Sky page + title + Settings button + Constellation capsule
    │       ├── painters/universe_painter.dart          # Pure CustomPainter (5-lobe clouds, Synthesis/Kept rims, wide-label fit)
    │       ├── providers/universe_provider.dart        # activePackIdProvider, packManifestProvider, universePackProvider, universeSessionProvider
    │       ├── simulation/                             # cloud_body.dart (visualHalfWidth), interaction_tuning.dart, spatial_grid.dart, spatial_metrics.dart, universe_simulation.dart
    │       └── widgets/                                # universe_canvas.dart, universe_loading_shell.dart, universe_error_state.dart
    ├── discovery/
    │   └── presentation/widgets/discovery_sheet.dart   # Editorial bottom sheet with Mutation stack (Gen 1→N), Send to Sky, Save
    ├── constellation/
    │   ├── domain/repositories/constellation_repository.dart # Discoveries (CRUD + lineage chain) & SavedAtoms CRUD
    │   ├── data/repositories/constellation_repository_impl.dart # Transactional persistence, createdAt DESC, corrupt-JSON resilience
    │   └── presentation/                               # constellation_page.dart (Discoveries & Kept Clouds tabs), constellation_detail_sheet.dart, constellation_provider.dart
    └── settings/
        └── presentation/pages/settings_page.dart       # Live Universe Pack switcher, Haptics/Sound toggles, Refresh the Sky

integration_test/
└── app_qa_test.dart                                    # Full live iOS Simulator interactive QA walkthrough

tool/
├── generate_pack_v2.py                                 # Deterministic generator for v2 core, Nocturne theme, and 3-pack manifest
├── data_core_v2_mutations.py                           # 150 handcrafted bespoke mutations for pack_core_v2
├── data_theme_nocturne.py                              # Nocturne & Quiet Craft theme pack (24 atoms, 64 edges, 16 discoveries, 48 mutations)
├── generate_brand_assets.py                            # 2x supersampled Sky app icon & native splash generator
└── visual_review.dart                                  # Screenshot/visual review entry point

assets/
├── data/
│   ├── pack_manifest.json                              # 3-pack manifest (default: pack_core_v2)
│   ├── universe_pack_v2.json                           # Core v2 pack (80 atoms, 236 edges, 50 discoveries, 150 bespoke mutations)
│   ├── pack_theme_nocturne.json                        # Theme pack #1 (24 atoms, 64 edges, 16 discoveries, 48 bespoke mutations)
│   └── universe_pack_v1.json                           # Preserved legacy v1 pack (36 atoms, 77 edges, 19 discoveries)
└── images/
    ├── app_icon.png                                    # Branded 1024×1024 HEUREKA Sky icon
    ├── splash_logo.png                                 # Native splash centerpiece
    └── splash_logo_android12.png                       # Android 12+ adaptive splash asset
```

---

## 3. Verified Architectural Invariants (Do Not Break)

1. **Zero-Lint Strictness**: `flutter analyze --fatal-infos --fatal-warnings` must pass with 0 issues under `strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_dynamic_calls`, and `unawaited_futures`.
2. **State Separation**: `UniverseSessionController` (Riverpod) owns logical state only; `UniverseSimulation` owns per-frame physics. Zero Riverpod emissions per frame, and idle sleeping simulations suppress redundant `notifyListeners()`.
3. **Pure Painter & Shared Geometry**: `UniversePainter.paint()` never mutates bodies, never advances timers, never reads Riverpod/repositories, uses zero per-path blur filters, and shares `CloudBody.labelAspectFor` / `visualHalfWidth` with `UniverseSimulation` bounds clamping.
4. **Intentional Collision + 2-Tier & Recursive Resolution**: Passive clouds never fuse; `findDiscovery` checks Tier-1 curated first, then category-aware Tier-2 Blueprint §10 synthesis, plus Gen 2+ recursive Discovery Cloud collisions.
5. **Local-First Drift v3**: Indexed `SavedDiscoveries` (`createdAt DESC`) + `DiscoveryLineages` + `SavedAtoms` + `AppPreferences`, with verified lossless `v1→v3` and `v2→v3` upgrades and corrupt-JSON resilience.

---

## 4. Current Dataset & Test Baseline

- **Manifest**: `assets/data/pack_manifest.json` (`5ead71158103bec0eaa39e69e1f974585b25d9a0c1d39903d2bfe8ee92f7761a`)
- **Core v2 (`pack_core_v2`)**: `35377d0ffdedf532ec11d95e2740fd2702733a793c67cbe11a9dd2335f8aad05` — `80` atoms, `236` edges, `50` curated discoveries (`150` bespoke mutations)
- **Theme #1 (`pack_theme_nocturne`)**: `45115f50aa3edbbce683b1966a12b7a55e07b784474a05c276adab5865edfc5e` — `24` atoms, `64` edges, `16` curated discoveries (`48` bespoke mutations)
- **Legacy v1 (`pack_core_01`)**: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159` *(byte-identical)*
- **Automated Tests (`62` unit/widget tests across 7 suites + `1` live iOS Simulator QA suite, 100% passing)**:
  - `test/collision_grammar_resolver_test.dart` — category-aware Tier 1/2 + recursive Gen 2+ unit tests + **exhaustive 3,160-pair core v2 matrix**
  - `test/data_validation_test.dart` — v1 hygiene + 3-pack manifest + v2 core & Nocturne editorial/bespoke mutation checks
  - `test/repository_test.dart` — 3-pack manifest, `loadPackById`, multi-pack switching, **concurrent in-flight deduplication**, malformed & future-schema rejection
  - `test/constellation_repository_test.dart` — Drift v3 round-trip, `createdAt DESC` order, `getDiscoveryById`, `SavedAtoms` CRUD, `AppPreferences`, corrupt-JSON resilience, lossless `v1→v3` & `v2→v3` upgrades with index checks
  - `test/controller_test.dart` — session state, weighted expansion, Living Sliding Window cap, recursive `sendDiscoveryToSky`, `UserTasteTracker` 60/25/15 selection
  - `test/simulation_test.dart` — V2 spatial engine, safe-area walls, graceful evaporation, **wide-label horizontal bounds + sleeping neighbor-push regression**, **idle repaint conservation**, and **40 unique simultaneous v2 atoms** stability proof
  - `test/widget_test.dart` — full Sky→Discovery→Mutate→Save→Constellation detail/delete vertical slice + Settings Nocturne live pack switching
  - `integration_test/app_qa_test.dart` — live iPhone 16 Pro (iOS 18.6) end-to-end walkthrough covering all Stage 1 user flows

---

## 5. Known Limitations & Post-MVP Scope

| Item | Status | Planned Pass |
| :--- | :--- | :--- |
| Live remote pack sync, daily Delta Packs, 4-stage Atom Refinery + `pgvector` dedup, World Events | Stage 1 ships offline with 2 curated v2 packs (`pack_core_v2` + `pack_theme_nocturne`) | **Pass 9** (Stage 2 — Living World) |
| Persisted behavioral taste weights, spatial Constellation map, branching Idea DNA tree | `UserTasteTracker` currently tracks 60/25/15 in-memory per session | **Pass 10** (Stage 3–4 — Personal Universe & Evolution) |
| `/forge/:discoveryId` (`MAKE IT` creation spec generator) | Honest `PlaceholderPage` stub by design | **Pass 11** (Stage 5–7 — Forge) |

---

## 6. Quick Handoff Verification Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter test integration_test/app_qa_test.dart -d <SIMULATOR_UDID>
flutter build ios --simulator --debug
```
