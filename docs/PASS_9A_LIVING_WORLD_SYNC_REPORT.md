# HEUREKA — Pass 9A: Living World Sync Engine & World Events Report

- **Date**: 2026-12-14
- **Milestone**: **Stage 2 — Living World (Phase 9A: Client Sync Engine, Delta Pack Merger, Deep-Branch Expansion Hook & World Events)**
- **Strict Analysis**: `flutter analyze --fatal-infos --fatal-warnings` → **0 issues**
- **Automated Tests**: **70/70** unit & widget tests passing across 8 suites (`flutter test`) + **1/1** live iOS Simulator end-to-end interactive QA walkthrough (`integration_test/app_qa_test.dart` on `iPhone 16 Pro`, iOS 18.6)

---

## 1. Scope & Architecture Delivered

### 1.1 Remote Manifest & Delta Pack Domain Layer
- **`LiveUniverseConfig` (`lib/core/config/live_universe_config.dart`)**:
  - Compile-time `--dart-define=HEUREKA_API_BASE_URL` / `HEUREKA_API_ANON_KEY` configuration. Defaults to strict offline-first mode (zero outbound calls) when unconfigured, ready to point directly at Supabase in Pass 9B without code edits.
- **`WorldEvent` (`lib/features/universe/domain/entities/world_event.dart`) & Extended `PackManifest` (`pack_manifest.dart`, `pack_manifest_parser.dart`)**:
  - Added Blueprint §12 `WorldEvent` (`museumNight`, `futureSignal`, `deepTime`, `chaos`, `dailyDrop`) and manifest v2 support with optional remote sync metadata (`remoteUrl`, `etag`, `checksumSha256`, `targetBasePackId`, `publishedAt`).
- **`UniversePackMerger` (`lib/features/universe/domain/services/universe_pack_merger.dart`)**:
  - Deterministic `O(N+E)` merger layering active Daily Drops, World Event delta packs, and dynamically expanded remote branches onto the active base pack while deduplicating atoms, stripping self/dangling edges, and preserving curated discoveries.

### 1.2 Drift v4 Remote Cache & `dio` ETag Sync Engine
- **Drift `schemaVersion = 4` (`lib/core/database/tables/heureka_tables.dart`, `app_database.dart`)**:
  - Added `CachedRemotePacks` (indexed on `kind`) and `SyncStates` (`endpoint`, `etag`, `manifestJson`, `lastSyncedAt`), plus `AppPreferencesRepository.getActiveEventIds()` / `setActiveEventIds()`.
  - Verified lossless migrations for `v1→v4`, `v2→v4`, and `v3→v4`.
- **`RemotePackSyncDataSource` (`lib/features/universe/data/datasources/remote_pack_sync_datasource.dart`)**:
  - Powered by `dio` with short timeouts (`4s`/`6s`), `If-None-Match` conditional requests (`304 Not Modified` short-circuit), and strict `PackManifestParser` / `UniversePackParser` validation before anything touches SQLite.
- **`LocalPackCacheStore` & `UniverseSyncService` (`lib/features/universe/data/repositories/`)**:
  - Hydrates locally cached remote packs on startup (0ms network wait), downloads fresh delta packs in the background, merges remote manifests with bundled packs, and degrades gracefully (`SyncOutcome.failedFallback`) on network or corrupt payload failures without poisoning existing cache.

### 1.3 Infinite Deep-Branch Expansion Hook (`POST /v1/expand` + 2-Hop Fallback)
- **`DeepBranchExpander` (`lib/features/universe/domain/repositories/deep_branch_expander.dart`) & `RemoteDeepBranchExpander` (`data/datasources/remote_deep_branch_expander.dart`)**:
  - Clean `POST /v1/expand` client transmitting `sourceAtom`, `visibleAtomIds`, `knownAtomIds`, and on-device `tasteWeights` (`UserTasteTracker.categoryWeights`), validating returned fragments through `UniversePackParser` and registering them live into `UniverseRepository.registerDynamicBranch(...)`.
- **Zero Dead-End Local 2-Hop Bridge (`UniverseRepository.twoHopNeighbors` & `UniverseSessionController.expandFrom`)**:
  - When a tapped cloud's direct 1-hop neighbors are all already on screen, `expandFrom` automatically bridges 2-hop weighted neighbors locally AND triggers the async remote `DeepBranchExpander` when configured.

### 1.4 First Playable World Event Delta Pack & Calm UI
- **`assets/data/pack_event_museum_night.json`** (generated via [`tool/data_event_museum_night.py`](../tool/data_event_museum_night.py)):
  - **12** museum/artifact/acoustic/time atoms, **27** edges (100% reachable, `out >= 2, in >= 1`), **6** curated discoveries, **18** bespoke mutations spanning all 7 `MutationAxis` values.
  - Layers seamlessly onto `pack_core_v2` or `pack_theme_nocturne`, immediately enabling both curated Museum Night discoveries and cross-pack Tier-2 collisions.
- **Settings & Sky UI**:
  - Added `WORLD EVENTS` toggle cards and quiet `LIVING UNIVERSE SYNC` status row to `SettingsPage`.
  - Added a whisper-quiet `✦ Museum Night` pill under the `HEUREKA` header in `UniversePage` only when an event overlay is active.

---

## 2. Verification Commands & Results

```bash
python3 tool/generate_pack_v2.py                                               # 4 packs + 1 World Event generated cleanly
dart run build_runner build                                                    # Drift v4 generated cleanly
dart format .                                                                  # 0 formatting issues
flutter analyze --fatal-infos --fatal-warnings                                 # No issues found!
flutter test                                                                   # 70/70 passed (8 suites)
flutter test integration_test/app_qa_test.dart -d 998C1957-0C73-410D-A427-F9812DC03A53  # 1/1 passed on iPhone 16 Pro
```

---

## 3. Next Step: Pass 9B — Live Supabase + `pgvector` Backend & Atom Refinery

With Pass 9A's client sync engine, Drift v4 cache, `UniversePackMerger`, `POST /v1/expand` client, and World Events UI 100% verified, Pass 9B plugs in the live backend:
1. Supabase Postgres + `pgvector` schema (`atoms`, `atom_edges`, `discoveries`, `packs`, `world_events`) with cosine-similarity deduplication.
2. Edge Functions: `GET /v1/manifest` (with ETag), `GET /v1/packs/:id`, and `POST /v1/expand` (taste-weighted semantic neighborhood + 4-stage Atom Refinery fallback).
3. Scheduled daily Delta Pack Refinery job emitting fresh daily drops into `pack_manifest`.
