# HEUREKA Pass 6 — Data Architecture v2 Report

## Manifest

- **Pass**: Pass 6 — Data Architecture v2 (Commercial-Grade Hardening)
- **Base Commit**: `03bd041 docs: establish living documentation baseline` (code base: `61239b5 feat: introduce HEUREKA spatial engine v2`)
- **Objective**: Replace the single hardcoded 36-atom JSON bundle with a commercial-grade, versioned multi-pack architecture, category-aware 2-tier Blueprint §10 collision resolution, 100% bespoke editorial mutations, Idea DNA / Mutation domain models, complete Drift v3 persistence, and zero-lint strict static analysis.
- **Protected Boundaries**: Riverpod↔Simulation separation, pure `UniversePainter`, V2 Spatial Engine tuning, Sky visual tokens, collision intent/cooldown, zero live AI/network dependencies, byte-identical legacy `universe_pack_v1.json`.
- **Dependencies Added**: None (`pubspec.yaml` unchanged).

---

## What Changed

### 1. Strict Commercial Analyzer & Zero-Lint Constitution
- Upgraded `analysis_options.yaml` with `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`, and strict production lints (`avoid_dynamic_calls`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `directives_ordering`, `prefer_const_constructors`, `prefer_final_locals`, `avoid_redundant_argument_values`, `always_declare_return_types`, etc.).
- Resolved all 86 findings across `lib/` and `test/` so **`flutter analyze --fatal-infos --fatal-warnings`** exits with **0 issues**.

### 2. True Multi-Pack Manifest & Modular Data Layer
- Added 3-pack `assets/data/pack_manifest.json` (`manifestVersion: 1`, `defaultPackId: "pack_core_v2"`):
  1. **`pack_core_v2`** (`assets/data/universe_pack_v2.json`, `schemaVersion: 2`, `kind: core`) — **80 atoms** across all 11 categories with real domain sources, **236 normalized edges** (`>= 2` outgoing & `>= 1` incoming edges per atom, 100% reachable), **50 Tier-1 curated discoveries**, and **150 100%-bespoke unique mutations** (zero template boilerplate).
  2. **`pack_theme_nocturne`** (`assets/data/pack_theme_nocturne.json`, `schemaVersion: 2`, `kind: theme`) — *"Nocturne & Quiet Craft"*, **24 atoms**, **64 normalized edges** (100% reachable), **16 Tier-1 curated discoveries**, and **48 bespoke unique mutations**, proving true multi-pack extensibility.
  3. **`pack_core_01`** (`assets/data/universe_pack_v1.json`, `schemaVersion: 1`, `kind: core`) — preserved legacy v1 compatibility fixture (unchanged SHA-256).
- Refactored `lib/features/universe/data/` into single-responsibility modules with zero `dynamic` calls:
  - `datasources/universe_asset_datasource.dart`
  - `parsers/json_validation_helpers.dart`
  - `parsers/pack_manifest_parser.dart`
  - `parsers/universe_pack_parser.dart`
  - `repositories/universe_repository_impl.dart` — path-keyed multi-pack caching, active index rebuilding on pack switch, `loadPackById`, `clearCache`, and **in-flight Future deduplication** for concurrent loads.
- Added `packManifestProvider` and `activePackIdProvider` in `universe_provider.dart`.

### 3. Category-Aware 2-Tier Collision Resolution (`CollisionGrammarResolver`)
- Built pure Dart `lib/features/universe/domain/services/collision_grammar_resolver.dart`:
  - **Tier 1 (`curated`)**: O(1) exact pair match from the active pack.
  - **Tier 2 (`synthesized`)**: Blueprint §10 / §22 5-layer grammar with dedicated natural-language handlers for `constraint` (`"Ephemeral"`, `"Once a Day"`, `"Offline Only"`), `businessModel`, `problem` inversion vs `desire`/`emotion` resonance, and connected same-layer tension, plus contextually selected 3-axis mutation seeds.
  - **Intentional Bounce**: Unconnected same-layer pairs return `null` to preserve tactile contrast.
- Verified exhaustively across **all 3,160 unordered pairs** in `pack_core_v2`: 50 curated, balanced Tier-2 synthesis rate, >300 intentional bounces, zero empty/malformed strings, zero duplicate IDs, sub-second total resolution.

### 4. Idea DNA, Complete Drift v3 Schema, Indexes & Resilience
- Added `lib/features/universe/domain/entities/discovery_lineage.dart` (`DiscoveryOriginType`, `MutationAxis`, `DiscoveryMutation`, `DiscoveryLineage`) and `Discovery.deriveMutation(...)`.
- Upgraded Drift `AppDatabase` to **`schemaVersion = 3`**:
  - `SavedDiscoveries`: v3 columns (`originType`, `sourcePackId`, `mutationsJson`) with lossless defaults + `@TableIndex` on `createdAt`.
  - `DiscoveryLineages`: full Idea DNA table + `@TableIndex` on `parentDiscoveryId`.
  - `AppPreferences`: local key-value preference table + typed `DriftAppPreferencesRepository` (`activePackId`, `hapticsEnabled`, `soundEnabled`).
  - `SavedAtoms`: complete CRUD (`saveAtom`, `getSavedAtoms`, `deleteAtom`, `isAtomSaved`) ready for Pass 7 `Hold — Keep`.
- Hardened `ConstellationRepositoryImpl`:
  - Deterministic newest-first ordering (`createdAt DESC, id ASC`), `getDiscoveryById`, transactional `saveDiscovery`/`deleteDiscovery`, root-to-child `getLineageChain`, and corrupt-JSON / unknown-enum safe decoding.
  - Verified lossless **`v1 → v3`** and **`v2 → v3`** upgrades including table & index creation.

---

## Verification

- `python3 tool/generate_pack_v2.py`: generated `universe_pack_v2.json` (80 / 236 / 50 + 150 bespoke mutations), `pack_theme_nocturne.json` (24 / 64 / 16 + 48 bespoke mutations), and 3-pack `pack_manifest.json`
- `dart run build_runner build`: succeeded
- `dart format .`: 50 files checked, 0 changes
- `flutter analyze --fatal-infos --fatal-warnings`: **`No issues found!`**
- `flutter test`: **54 / 54 passed** across 7 suites (including exhaustive 3,160-pair grammar matrix, 198 bespoke mutation hygiene, 100% graph reachability, concurrent in-flight dedup, corrupt JSON resilience, v1/v2→v3 migrations with indexes, and **40 unique simultaneous v2 atoms** simulation scale test)
- `flutter build ios --simulator --debug` + live install/launch on **iPhone 16 Pro (iOS 18.6) Simulator**: verified visually via screenshot
- Dataset checksums (SHA-256):
  - `assets/data/universe_pack_v1.json`: `63e69b23f2092ccc371853a34b5c94f338201fbd2d6828bdb32542d69019d159` *(unchanged)*
  - `assets/data/universe_pack_v2.json`: `35377d0ffdedf532ec11d95e2740fd2702733a793c67cbe11a9dd2335f8aad05`
  - `assets/data/pack_theme_nocturne.json`: `45115f50aa3edbbce683b1966a12b7a55e07b784474a05c276adab5865edfc5e`
  - `assets/data/pack_manifest.json`: `5ead71158103bec0eaa39e69e1f974585b25d9a0c1d39903d2bfe8ee92f7761a`

---

## Honest Self-Critique & Next Handoff

- All domain, parser, collision, preference, and persistence infrastructure for Stage 1 MVP is now complete and battle-tested.
- User-facing UI for **Mutation interactions**, **Constellation detail / Idea DNA viewer / delete**, **`Hold — Keep` atom saving**, **pack switcher UI**, and **minimal sound layer** intentionally remain for **Pass 7 (Core Loop Completion)** and **Pass 8 (Spatial & Productization Polish)**.
