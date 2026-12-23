# HEUREKA — Current State (Living Snapshot)

> **Living Document**: Every completed pass must update this snapshot before handoff.
> - **Last Updated**: 2026-12-23
> - **Completed Pass**: **Pass 14 — 1.0 Complete Release Candidate + Full Bilingual Daily Signals (EN/KO Bundled + Live `refinery-daily` Auto-KO, Auto Daily Signal Sky Pill, 20-Cloud Breathing Room, Live 0-Won `v1-fuse` AI via `gemini-3-flash-preview`, `KoJosa` Korean Particles, SkyMood & Star Map Polish)**
> - **Next Active Phase**: **Final User Review → TestFlight Beta #3 (`1.0.0+3`) Upload & App Store 1.0 Submission** (see [`ROADMAP.md`](./ROADMAP.md))

---

## 1. Executive Summary

HEUREKA is a Flutter mobile-first creativity game (**"Play First, Produce Later"**). All planned **Stages 1–7 (Passes 0–11)**, the **live 0-won automated Gemini Living World refinery (Pass 11.5)**, **Pass 12 sensory polish**, **Pass 13 App Store Connect / TestFlight Beta #1**, **Pass 13.5 120Hz zero-alloc/zero-blur engine overhaul (Beta #2)**, and **Pass 14 1.0 Complete Release Candidate** are complete, verified, and zero-placeholder: zero-allocation 120Hz spatial physics (balanced 20-cloud phone / 36-cloud tablet breathing room) + dual-`RepaintBoundary` zero-blur canvas, offline-first `dio` ETag sync + live Seoul Supabase Postgres 17 / `pgvector(768)` backend (`gdgukbsomzavajjhdmkg`) with auto-activated daily `06:00 KST` Gemini drops & 1-tap Sky `Daily Signal` pill, permanently cached 0-won live `POST /v1/fuse` Gen 2+ editorial AI synthesis (leading with `gemini-3-flash-preview`, quiet pending pill transitioning to `✦ 라이브 AI` / `✦ Live AI`), full **Korean & English (`한국어 / English`)** UI + natural `KoJosa` particles + Forge + Poster Card + 100% curated Korean content bundle (`assets/data/l10n_ko.json`: 115 atoms / 72 discoveries / 216 mutations), redesigned sleek editorial Settings with segmented language switcher & collapsible past signals, Drift v4 persistence, interactive 60fps Spatial Constellation Star Map (widened for 2-line Korean labels), `/forge/:discoveryId` **Forge (`MAKE IT`)**, bespoke ambient Sky WAV audio, and native full-body swipe-down sheet dismissal (`SkyDismissibleSheet`) — all with 0 strict lints, **99 passing unit/widget tests across 13 suites**, and full live `iPhone 16 Pro` EN/KO E2E QA.

---

## 2. Codebase Map

```text
lib/
├── main.dart                                           # App entry, StartupProfileProbe, Stateful HeurekaApp owning GoRouter
├── app/
│   ├── router/
│   │   ├── app_router.dart                             # createAppRouter(): /universe, /constellation, /settings, /forge/:discoveryId (ForgePage)
│   │   └── app_routes.dart                             # Route path constants
│   └── theme/
│       └── universe_theme.dart                         # HeurekaTokens & UniverseThemeData.sky
├── core/
│   ├── config/live_universe_config.dart                # Compile-time HEUREKA_API_BASE_URL / ANON_KEY config (offline-first default)
│   ├── database/
│   │   ├── app_database.dart                           # Drift AppDatabase (schemaVersion = 4, lossless v1->v2->v3->v4 + indexes)
│   │   ├── app_database.g.dart                         # Generated Drift code
│   │   └── tables/heureka_tables.dart                  # SavedAtoms, SavedDiscoveries, DiscoveryLineages, AppPreferences, CachedRemotePacks, SyncStates
│   ├── debug/startup_profile_probe.dart                # Compile-time opt-in startup timing probe
│   ├── errors/app_failure.dart                         # Typed AppFailure
│   ├── preferences/app_preferences_repository.dart     # Typed Drift-backed AppPreferencesRepository (+activeEventIds, tasteSnapshot, onboarding)
│   ├── services/
│   │   ├── feedback_service.dart                       # Unified non-blocking haptics + bespoke Sky WAV audio bridge (com.heureka/audio)
│   │   └── sky_share_service.dart                      # Native share sheet PNG poster bridge (com.heureka/share) with clipboard fallback
│   ├── widgets/
│   │   └── sky_dismissible_sheet.dart                  # Full-body swipe-down sheet dismiss wrapper (top-of-scroll gated + velocity snap-back)
│   └── providers/
│       ├── database_provider.dart                      # AppDatabase provider
│       ├── feedback_provider.dart                      # FeedbackService & SkyShareService providers
│       └── preferences_provider.dart                   # AppPreferencesRepository provider
└── features/
    ├── universe/
    │   ├── domain/
    │   │   ├── entities/                               # idea_atom.dart, atom_edge.dart, discovery.dart, discovery_lineage.dart, universe_pack.dart, pack_manifest.dart, world_event.dart
    │   │   ├── repositories/
    │   │   │   ├── universe_repository.dart            # Manifest, multi-pack, delta merge, dynamic branch, 2-hop & 2-tier discovery contract
    │   │   │   └── deep_branch_expander.dart           # Stage 2 POST /v1/expand contract
    │   │   └── services/
    │   │       ├── collision_grammar_resolver.dart     # Category-aware Blueprint §10 2-tier & recursive Gen 2+ resolver
    │   │       ├── taste_profile_tracker.dart          # On-device 60/25/15 balanced topic selection tracker
    │   │       └── universe_pack_merger.dart           # Deterministic O(N+E) base + delta + dynamic branch merger
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── universe_asset_datasource.dart      # Bundled asset I/O + AppFailureCode.packRead
    │   │   │   ├── remote_pack_sync_datasource.dart    # Dio ETag (304) remote manifest & pack fetch + strict validation
    │   │   │   └── remote_deep_branch_expander.dart    # Dio POST /v1/expand client with silent offline fallback
    │   │   ├── parsers/                                # json_validation_helpers.dart, pack_manifest_parser.dart, universe_pack_parser.dart
    │   │   └── repositories/
    │   │       ├── universe_repository_impl.dart       # In-flight dedup, path/id cache, delta merger, O(1) indexes, 2-hop & 2-tier lookup
    │   │       ├── local_pack_cache_store.dart         # Drift v4 CRUD store for CachedRemotePacks & SyncStates
    │   │       └── universe_sync_service.dart          # Offline-first hydration + ETag background sync + delta resolution
    │   └── presentation/
    │       ├── debug/interaction_profile_probe.dart    # Compile-time frame/simulation probe
    │       ├── pages/universe_page.dart                # Main Sky page + title + active World Event pill + Settings + Constellation capsule
    │       ├── painters/universe_painter.dart          # Static SkyBackdropPainter (zero-blur) + persistent UniversePainter (bounded cache + TextPainter.dispose)
    │       ├── providers/universe_provider.dart        # Sync, active pack/event, merged universePackProvider, session controller + deep-branch hook
    │       ├── simulation/                             # cloud_body.dart (precomputed geometry), interaction_tuning.dart, spatial_grid.dart (zero-alloc int-keyed), spatial_metrics.dart, universe_simulation.dart (ResolvedEdge)
    │       └── widgets/                                # universe_canvas.dart (dual RepaintBoundary), sky_onboarding_overlay.dart, universe_loading_shell.dart, universe_error_state.dart
    ├── discovery/
    │   └── presentation/widgets/                       # discovery_sheet.dart (Mutation stack, Send to Sky, Save, Share), sky_share_card_sheet.dart (4:5 PNG poster card)
    ├── constellation/
    │   ├── domain/repositories/constellation_repository.dart
    │   ├── data/repositories/constellation_repository_impl.dart
    │   └── presentation/                               # constellation_page.dart, constellation_detail_sheet.dart, constellation_map_view.dart, constellation_map_layout.dart, constellation_provider.dart
    ├── forge/
    │   ├── domain/
    │   │   ├── entities/forge_spec.dart                # ForgeBuildMode, ForgeMilestone, ForgeSpec (+toMarkdownHandoff)
    │   │   └── services/forge_spec_synthesizer.dart    # Pure deterministic <1ms build spec synthesizer
    │   └── presentation/                               # forge_page.dart (/forge/:discoveryId), forge_provider.dart
    └── settings/
        └── presentation/pages/settings_page.dart       # Universe Pack switcher, World Events delta toggle, Haptics/Sound, Refresh the Sky, Sync status

integration_test/
└── app_qa_test.dart                                    # Full live iOS Simulator interactive QA walkthrough (incl. World Event overlay)

supabase/
├── config.toml                                         # Supabase CLI config (Postgres 17, Edge Function JWT settings)
├── README.md                                           # 4-step live deploy & secrets guide
├── seed.sql                                            # Deterministic 768-d pgvector seed (3 packs, 1 event, 115 atoms, 327 edges, 72 discoveries)
├── migrations/
│   └── 20261214000001_living_universe_pgvector.sql     # 7 RLS tables, HNSW pgvector(768), match_similar_atoms & expand_atom_branch RPCs
└── functions/
    ├── _shared/                                        # http.ts (CORS/ETag), supabase.ts, gemini.ts (gemini-3.5-flash-lite + fallback), embedding.ts (gemini-embedding-001 768-d + FNV-1a fallback)
    ├── v1-manifest/index.ts                            # GET /functions/v1/v1-manifest (ETag 304)
    ├── v1-packs/index.ts                               # GET /functions/v1/v1-packs?id=... (ETag 304)
    ├── v1-expand/index.ts                              # POST /functions/v1/v1-expand (pgvector + taste boost + Gemini 3.5 Flash-Lite)
    └── refinery-daily/index.ts                         # Automated 4-stage Refinery (HN/Wiki/arXiv ingest -> Gemini batch -> 768d pgvector dedup -> dailyDrop pack + event, scheduled 06:00 KST)

tool/
├── generate_pack_v2.py                                 # Deterministic generator for v2 core, Nocturne theme, Museum Night event, and v2 manifest
├── data_core_v2_mutations.py                           # 150 handcrafted bespoke mutations for pack_core_v2
├── data_theme_nocturne.py                              # Nocturne & Quiet Craft theme pack (24 atoms, 64 edges, 16 discoveries, 48 mutations)
├── data_event_museum_night.py                          # Museum Night World Event delta pack (12 atoms, 27 edges, 6 discoveries, 18 mutations)
├── seed_supabase.py                                    # Generates supabase/seed.sql with 768-d pgvector embeddings
├── verify_pass9b_contract.py                           # Automated RLS / pgvector / Edge Function contract audit
├── generate_brand_assets.py                            # 2x supersampled Sky app icon & native splash generator
├── generate_sky_audio.py                               # Deterministic 5-chime 44.1kHz Sky WAV synthesizer (assets/audio/)
└── visual_review.dart                                  # Screenshot/visual review entry point

assets/
├── audio/                                              # 5 bespoke Sky acoustic WAV chimes (145 KB total)
├── data/
│   ├── pack_manifest.json                              # v2 manifest: 4 packs + 1 World Event (default: pack_core_v2)
│   ├── universe_pack_v2.json                           # Core v2 pack (80 atoms, 236 edges, 50 discoveries, 150 bespoke mutations)
│   ├── pack_theme_nocturne.json                        # Theme pack #1 (24 atoms, 64 edges, 16 discoveries, 48 bespoke mutations)
│   ├── pack_event_museum_night.json                    # World Event #1 (12 atoms, 27 edges, 6 discoveries, 18 bespoke mutations)
│   └── universe_pack_v1.json                           # Preserved legacy v1 pack (36 atoms, 77 edges, 19 discoveries)
└── images/
    ├── app_icon.png
    ├── splash_logo.png
    └── splash_logo_android12.png
```

---

## 3. Verified Architectural Invariants (Do Not Break)

1. **Zero-Lint Strictness**: `flutter analyze --fatal-infos --fatal-warnings` must pass with 0 issues under `strict-casts`, `strict-inference`, `strict-raw-types`, `avoid_dynamic_calls`, and `unawaited_futures`.
2. **State Separation & Idle Conservation**: `UniverseSessionController` owns logical state only; `UniverseSimulation` owns per-frame physics, clamps wide silhouettes (including sleeping neighbor pushes), and skips `notifyListeners()` while idle.
3. **Pure Painter & Shared Geometry**: `UniversePainter.paint()` never mutates bodies, never advances timers, never reads Riverpod/repositories, and shares `CloudBody.labelAspectFor` / `visualHalfWidth`.
4. **Offline-First & Validated Sync**: Startup never blocks on network; every remote manifest, delta pack, and `POST /v1/expand` fragment is validated through `PackManifestParser` / `UniversePackParser` before caching or merging.
5. **Local-First Drift v4**: Indexed `SavedDiscoveries`, `DiscoveryLineages`, `SavedAtoms`, `AppPreferences`, `CachedRemotePacks`, and `SyncStates`, with verified lossless `v1→v4`, `v2→v4`, and `v3→v4` upgrades.

---

## 4. Current Dataset & Test Baseline

- **Manifest**: `assets/data/pack_manifest.json` (`d2e4b3ddb9bd66640f0dd920c5f23c6a99b828b082da3485a061cdf7d4aeadc7`)
- **Core v2 (`pack_core_v2`)**: `80` atoms, `236` edges, `50` curated discoveries (`150` bespoke mutations)
- **Theme #1 (`pack_theme_nocturne`)**: `24` atoms, `64` edges, `16` curated discoveries (`48` bespoke mutations)
- **World Event #1 (`pack_event_museum_night`)**: `5c523cdab820639aba5978fcb2f384c2aed76a8e6983c3b5035bffeaf15e7294` — `12` atoms, `27` edges, `6` curated discoveries (`18` bespoke mutations, all 7 axes)
- **Legacy v1 (`pack_core_01`)**: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159` *(byte-identical)*
- **Automated Tests (`99` unit/widget tests across 13 suites + `1` live iOS Simulator QA suite + Pass 9B SQL contract audit, 100% passing)**:
  - `test/complete_rc_test.dart` — 20-cloud phone capacity, newest-first `PackManifest.latestDailyEvent`/`sortedEvents`, upgraded non-template Gen 2+ collision grammar, `KoJosa` Korean batchim particle checks, inline Korean Daily Signal parsing (`labelKo`/`summaryKo`/`titleKo`/`pitchKo`/`whyItWorksKo`/`possibleFormsKo`), Korean `ForgeSpecSynthesizer` & Markdown handoff, Settings `EN ↔ 한국어` toggle, and 100% `assets/data/l10n_ko.json` coverage (115 atoms / 72 discoveries / 216 mutations)
  - `test/performance_and_sheet_test.dart` — zero-duplicate/zero-miss `SpatialGrid` half-neighborhood sweep, 40-body + 60-edge 120Hz step benchmark (`< 2.0ms/step` in unoptimized VM), large-`dt` app-resume clamp, and `SkyDismissibleSheet` full-body dismiss / mid-scroll guard / top-handle mid-scroll dismiss / snap-back tests
  - `test/sensory_and_share_test.dart` — bespoke Sky WAV audio feedback gating, 2-beat `SkyOnboardingOverlay` progression, and 4:5 `SkyShareCardSheet` poster rendering & share export
  - `test/forge_spec_synthesizer_test.dart` — deterministic tailored `ForgeSpec` & Markdown handoff verification across all 4 `ForgeBuildMode`s
  - `test/personal_universe_test.dart` — persistent `TasteSnapshot` Drift round-trip, `SkyMood` biasing, multi-generation `getLineageFamily` tree reconstruction, and deterministic `ConstellationMapLayout` + hit-testing
  - `test/living_world_sync_test.dart` — `UniversePackMerger`, 2-hop non-dead-end expansion, mock `Dio` 200/304 ETag sync + offline cold-restart hydration, corrupt remote rejection, `POST /v1/expand` live session injection & offline fallback
  - `test/collision_grammar_resolver_test.dart` — Tier 1/2 + recursive Gen 2+ + exhaustive 3,160-pair core v2 matrix
  - `test/data_validation_test.dart` — v1 hygiene + v2 manifest + Core v2, Nocturne, and Museum Night editorial/bespoke checks
  - `test/repository_test.dart` — 4-pack + World Event manifest, `loadPackById`, in-flight dedup, malformed & future-schema rejection
  - `test/constellation_repository_test.dart` — Drift v4 round-trip, `SavedAtoms`, `AppPreferences` (+activeEventIds), lossless `v1→v4`, `v2→v4`, `v3→v4` upgrades
  - `test/controller_test.dart` — session state, weighted expansion, Living Sliding Window cap, recursive `sendDiscoveryToSky`, `UserTasteTracker`
  - `test/simulation_test.dart` — V2 spatial engine, safe-area walls, wide-label bounds + sleeping neighbor-push regression, idle repaint conservation, 40-body proof
  - `test/widget_test.dart` — Sky→Discovery (incl. tap-outside dismiss)→Mutate→Save→Constellation vertical slice + Settings Nocturne switch & Museum Night World Event live overlay
  - `integration_test/app_qa_test.dart` — live iPhone 16 Pro (iOS 18.6) end-to-end walkthrough

---

## 5. Known Limitations & Next Stage Scope

| Item | Status | Planned Pass |
| :--- | :--- | :--- |
| Live Supabase deployment (`heureka`, Seoul `ap-northeast-2`) | **LIVE** (`gdgukbsomzavajjhdmkg`, 5 Edge Functions incl. cached `v1-fuse` leading with `gemini-3-flash-preview`, DB advisors 0 issues, 200/304 verified) | **Done (Pass 9B / 14)** |
| Gemini API key (`GEMINI_API_KEY` Supabase Secret) for live distillation & `v1-fuse` | **ACTIVE** (live uncached KO/EN `v1-fuse` HTTP 200 in 5.2–9.7s, cached 1.26s; daily `06:00 KST` drops confirmed live through `2026-12-23`) | **Done (Pass 11.5 / 14)** |
| Bilingual `Daily Signal` packs from `refinery-daily` | **LIVE** (`20261223000001_bilingual_ko_columns.sql` applied; `refinery-daily` generates EN+KO in the same single daily Gemini call at 0 extra cost; `v1-packs` serves inline `labelKo`/`summaryKo`/`titleKo`; all 6 published daily packs backfilled) | **Done (Pass 14.1)** |

---

## 6. Quick Handoff Verification Commands

```bash
flutter pub get
dart run build_runner build
dart format .
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter test integration_test/app_qa_test.dart -d <SIMULATOR_UDID>
flutter build ios --simulator --debug
```
