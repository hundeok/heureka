# HEUREKA — Master Roadmap & Pass Tracker

> **Living Document**: Update this tracker at the end of every pass.
> Every completed pass must produce a report (`docs/PASS_<N>_<NAME>_REPORT.md` or historical `docs/CODEX_*_REPORT.md`), update [`CURRENT_STATE.md`](./CURRENT_STATE.md), and keep `flutter analyze --fatal-infos --fatal-warnings` + `flutter test` 100% green.

---

## 1. Completed Passes (Stage 1 Local MVP: Passes 0–8)

| Pass | Name | Status | Commit | Summary & Report |
| :--- | :--- | :---: | :---: | :--- |
| **Pass 0** | Audited Baseline | ✅ Done | `d5e5219` | Purged Flame/Forge2D/AI SDK prototype; established audited clean Flutter baseline. ([Audit](./CODEX_TAKEOVER_AUDIT.md)) |
| **Pass 1** | Core Integrity | ✅ Done | `6379c93` | O(1) directional graph index, runtime pack validation, intentional collision + pair cooldown, Drift v1→v2 persistence, vertical-slice test. ([Report](./CODEX_CORE_INTEGRITY_REPORT.md)) |
| **Pass 2** | Interaction Polish | ✅ Done | `8bc2a33` | Centralized `InteractionTuning`, release damping/deadzone/cap, 240ms fusion delay, success/fail pulses, haptics, profile probe. ([Report](./CODEX_INTERACTION_POLISH_REPORT.md)) |
| **Pass 3** | Visual / UX Polish | ✅ Done | `3ce0f29` | Editorial Sky identity (`HeurekaTokens`, `UniverseThemeData.sky`), redesigned `DiscoverySheet`, `ConstellationPage`, branded loading/error states. ([Report](./CODEX_VISUAL_UX_POLISH_REPORT.md)) |
| **Pass 4** | Visual Refinement | ✅ Done | `aaad0d1` | Procedural 5-lobe asymmetric clouds, removed per-path blur (27ms → 2–4ms iPad raster), adaptive initial layout, atmospheric Constellation capsule. ([Report](./CODEX_VISUAL_REFINEMENT_REPORT.md)) |
| **Pass 5** | Physics / Spatial Engine V2 | ✅ Done | `61239b5` | Removed center collapse; bounded BFS cluster anchors, degree-normalized attraction, `SpatialGrid`, `1/120s` fixed timestep, Sleep/Wake, 42 tests green. ([Report](./CODEX_SPATIAL_ENGINE_V2_REPORT.md)) |
| **Pass 6** | Data Architecture v2 | ✅ Done | `143ea9b` | Strict zero-lint analyzer (`--fatal-infos --fatal-warnings`), 3-pack manifest (`pack_core_v2` 80/236/50 + `pack_theme_nocturne` 24/64/16 + legacy v1; 100% reachable), 198 bespoke mutations, category-aware 2-tier `CollisionGrammarResolver` (3,160-pair verified), modular parsers + in-flight dedup, indexed Drift v3 (`SavedAtoms`, `SavedDiscoveries`, `DiscoveryLineages`, `AppPreferences`), 40-body sim proof, 54 tests green. ([Report](./PASS_6_DATA_ARCHITECTURE_V2_REPORT.md)) |
| **Pass 7** | Core Loop Completion & Living Window | ✅ Done | `386bf1d` | In-sheet Mutation stack + Idea DNA evolution, recursive Discovery Clouds (`Send to Sky` → Gen 2+ collisions), Living Sliding Window evaporation (24 phone / 40 tablet), physics safe-area walls, `ConstellationDetailSheet` (Idea DNA timeline, Evolve Further, Delete), `Hold — Keep` atom orbit + Kept Clouds tab, on-device `UserTasteTracker` (60/25/15), unified `FeedbackService`, 59 tests green. ([Report](./PASS_7_CORE_LOOP_COMPLETION_REPORT.md)) |
| **Pass 8** | Spatial & Productization Polish | ✅ Done | *(ready to commit)* | Wide-label horizontal cloud bounds (`visualHalfWidth`) + sleeping neighbor-push clamping fix, true idle repaint conservation (`hasActiveMotion`), editorial `SettingsPage` (live `pack_core_v2` ↔ `pack_theme_nocturne` switcher, Haptics/Sound toggles, Refresh the Sky), scoped `createAppRouter()`, branded Sky app icons & native splash assets, 62 unit/widget tests + live iPhone 16 Pro interactive QA suite (`integration_test/app_qa_test.dart`) 100% green. ([Report](./PASS_8_PRODUCTIZATION_POLISH_REPORT.md)) |

---

## 2. Stage 1 — Thought Playground (Local MVP) — ✅ COMPLETE

Aligned with [`PRODUCT_BLUEPRINT.md`](./PRODUCT_BLUEPRINT.md) §28 MVP criteria: touching, expanding, colliding, mutating, sending discoveries back to the sky, keeping atoms/discoveries in Constellation, and switching themed universes all run smoothly offline with zero login, zero AI chat, and zero clutter.

---

## 3. Post-MVP Expansion (Stages 2–7: Passes 9–11+)

### 🔜 Pass 9 — Stage 2: Living World (Infinite Topics & Sync) *(Next Active Pass)*
- **Objective**: Turn the local Thought Playground into an infinitely regenerating, fresh-every-day Living Universe without compromising instant 60fps local feel.
- **Planned Architecture**:
  1. **Server-Side 4-Stage Atom Refinery**: Ingest public knowledge/culture/research/tech friction streams → LLM distill to 1–3 word `IdeaAtom` candidates → `pgvector` semantic deduplication + editorial quality gate → automated graph edge + seed discovery synthesis.
  2. **Manifest Delta Sync**: Introduce `dio` + ETag/signed manifest sync downloading daily/weekly **Delta Packs** and seasonal **World Events** (*Museum Night*, *Future Signal*, *Deep Time*, *Chaos*) directly into Pass 6's `pack_manifest.json` + local cache architecture.
  3. **On-Demand Deep Branching (`POST /v1/expand`)**: When a user taps into deeply explored branches beyond local neighbors, seamlessly fetch curated/refined adjacent atoms with instant local fallback.

### Pass 10 — Stage 3–4: Personal Universe & Idea Evolution
- Persist `UserTasteTracker` behavioral signals (implicit tap/expand/collide/keep/mutate affinity) into Drift + optional sync to drive the **60% familiar / 25% adjacent / 15% unexpected** ratio (Blueprint §21) across daily Delta Packs.
- Spatial Constellation map clustering related discoveries + interactive multi-generation Idea DNA tree exploration + optional soft Mood seed.

### Pass 11 — Stage 5–7: Forge (`MAKE IT`) & AI Creation Gateway
- Crystallize chosen discoveries into actionable build specs (1-line definition, MVP scope, non-goals, 1/3/7-day plan, master agent handoff doc) via `/forge/:discoveryId` without ever polluting the core playground loop.

---

## 4. Living Documentation Protocol (Every Pass)

At the close of every pass, before committing or handing off:
1. Write a concise pass report in `docs/PASS_<N>_<SLUG>_REPORT.md` (manifest, scope, architectural impact, verification commands & results, honest remaining issues).
2. Update [`docs/CURRENT_STATE.md`](./CURRENT_STATE.md) (commit hash, codebase map, dataset/test numbers, resolved & newly discovered debt).
3. Update [`docs/ROADMAP.md`](./ROADMAP.md) (mark pass ✅ Done with commit hash and report link; promote next pass).
4. Update [`README.md`](../README.md) status box if pass number, test count, or commands changed.
