# HEUREKA — Master Roadmap & Pass Tracker

> **Living Document**: Update this tracker at the end of every pass.
> Every completed pass must produce a report (`docs/PASS_<N>_<NAME>_REPORT.md` or historical `docs/CODEX_*_REPORT.md`), update [`CURRENT_STATE.md`](./CURRENT_STATE.md), and keep `flutter analyze` + `flutter test` 100% green.

---

## 1. Completed Passes (Foundation: Passes 0–5)

| Pass | Name | Status | Commit | Summary & Report |
| :--- | :--- | :---: | :---: | :--- |
| **Pass 0** | Audited Baseline | ✅ Done | `d5e5219` | Purged Flame/Forge2D/AI SDK prototype; established audited clean Flutter baseline. ([Audit](./CODEX_TAKEOVER_AUDIT.md)) |
| **Pass 1** | Core Integrity | ✅ Done | `6379c93` | O(1) directional graph index, runtime pack validation, intentional collision + pair cooldown, Drift v1→v2 persistence, vertical-slice test. ([Report](./CODEX_CORE_INTEGRITY_REPORT.md)) |
| **Pass 2** | Interaction Polish | ✅ Done | `8bc2a33` | Centralized `InteractionTuning`, release damping/deadzone/cap, 240ms fusion delay, success/fail pulses, haptics, profile probe. ([Report](./CODEX_INTERACTION_POLISH_REPORT.md)) |
| **Pass 3** | Visual / UX Polish | ✅ Done | `3ce0f29` | Editorial Sky identity (`HeurekaTokens`, `UniverseThemeData.sky`), redesigned `DiscoverySheet`, `ConstellationPage`, branded loading/error states. ([Report](./CODEX_VISUAL_UX_POLISH_REPORT.md)) |
| **Pass 4** | Visual Refinement | ✅ Done | `aaad0d1` | Procedural 5-lobe asymmetric clouds, removed per-path blur (27ms → 2–4ms iPad raster), adaptive initial layout, atmospheric Constellation capsule. ([Report](./CODEX_VISUAL_REFINEMENT_REPORT.md)) |
| **Pass 5** | Physics / Spatial Engine V2 | ✅ Done | `61239b5` | Removed center collapse; bounded BFS cluster anchors, degree-normalized attraction, `SpatialGrid`, `1/120s` fixed timestep, Sleep/Wake, 42 tests green. ([Report](./CODEX_SPATIAL_ENGINE_V2_REPORT.md)) |

---

## 2. Stage 1 — Thought Playground (Local MVP Completion: Passes 6–8)

Aligned with [`PRODUCT_BLUEPRINT.md`](./PRODUCT_BLUEPRINT.md) §28 MVP criteria: prove that touching, expanding, colliding, mutating, and keeping ideas feels irresistibly alive using local data — with zero login, zero AI chat, and zero clutter.

### 🔜 Pass 6 — Data Architecture v2 *(Next Active Pass)*
- **Objective**: Upgrade from a single static 36-atom JSON bundle to a scalable, versioned, multi-pack data architecture with high-quality collision density and Idea DNA / Mutation foundations.
- **Planned Scope**:
  1. **Manifest & Pack Schema v2**: Decouple hardcoded single-file loading into a pack manifest + versioned pack schema (`schemaVersion: 2`) capable of loading core, theme, and future daily packs while keeping backward compatibility with v1 pack parsing.
  2. **2-Tier Collision Resolution**:
     - **Tier 1 — Curated Exact Discoveries**: Significantly expand curated, non-filler exact discoveries across expanded atoms & edges.
     - **Tier 2 — Grammar-Based Compatible Synthesis**: Implement Blueprint §10 combination grammar (`Desire/Problem × Mechanism × Technology × Worldview/VisualMotif × Medium/Form`) so heterogeneous cross-layer collisions produce coherent, meaningful structured discoveries without mindless randomness.
  3. **Idea DNA & Mutation Domain Model**: Extend `Discovery` with lineage/origin metadata (`originType`, `parentDiscoveryId`, `mutationAxis`, `createdAt`) and pre-structured mutation definitions so Pass 7 UI plugs in cleanly.
  4. **Drift Schema v3 & Lossless Migration**: Add persistence support for Idea DNA lineage / mutations and `createdAt` preservation, with deterministic `v1 → v2 → v3` SQLite migration tests.
  5. **Validation & Verification**: Semantic hygiene tests for v2 packs, 2-tier collision determinism tests, repository/migration tests, `flutter analyze`, `flutter test`, and iOS Simulator verification.
- **Protected Boundaries**: Keep Riverpod↔Simulation separation, pure `UniversePainter`, V2 spatial engine tuning, Sky design tokens, and zero network/LLM dependencies.

### ⬜ Pass 7 — Core Loop Completion (Play & Evolution)
- **Objective**: Close every remaining loop in Blueprint §27 (`Touch → Expand → Collide → Discover → Mutate or Save → Continue Wandering`).
- **Planned Scope**:
  1. **Mutation Interaction**: Mutate button / mutation clouds from `DiscoverySheet` (e.g., *Smaller*, *As a Game*, *Stranger*, *Without AI*, *Solo-buildable*) creating derived discoveries with full Idea DNA lineage.
  2. **Constellation Depth**: Tapping saved Constellation cards opens a dedicated detail sheet showing Idea DNA ancestry, atom ingredients, possible forms, and delete/archive management.
  3. **Hold — Keep**: Long-press gesture on Universe clouds to keep favorite atoms in personal orbit (`SavedAtoms` table already exists).
  4. **Minimal Sound Layer**: Tasteful, low-volume procedural or lightweight asset resonance for tap, spawn, collision, and rare emergence (Blueprint §24) with mute toggle.

### ⬜ Pass 8 — Spatial & Productization Polish (MVP Release Ready)
- **Objective**: Polish the remaining tactile/visual imperfections and ship a TestFlight-ready Stage 1 MVP.
- **Planned Scope**:
  1. **Physics Safe-Area Walls**: Apply top title / Dynamic Island and bottom Constellation capsule safe insets consistently inside `UniverseSimulation` boundary clamping, not only initial placement.
  2. **Elliptical Cloud Label Fit**: Adjust width/padding heuristics so longer labels (e.g., `On-device Voice`) breathe comfortably inside 5-lobe cloud silhouettes.
  3. **True Idle Repaint Conservation**: Suppress redundant `notifyListeners()` ticks when all bodies are sleeping and ambient drift is below visual threshold.
  4. **App Identity Assets & Minimal Settings**: Add real `app_icon.png` / `splash_logo.png` assets, regenerate native launcher/splash, and replace `/settings` placeholder with minimal preferences (haptics, sound, active pack selector, reset session).

---

## 3. Post-MVP Expansion (Stages 2–7: Passes 9–11+)

Only begin after Stage 1 MVP playtesting validates the three core questions in Blueprint §28.

| Pass | Blueprint Stage | Core Focus |
| :--- | :--- | :--- |
| **Pass 9** | **Stage 2 — Living World** | Backend ingestion pipeline (Wikipedia, GitHub, museums/culture, research, social friction → distilled Idea Atoms); daily/weekly remote packs via manifest sync (`dio` reintroduced here); World Events (*Museum Night*, *Future Signal*, *Deep Time*, *Chaos*). |
| **Pass 10** | **Stage 3–4 — Personal Universe & Idea Evolution** | 60% familiar / 25% adjacent / 15% unexpected personalization ratio (Blueprint §21); spatial Constellation map clustering related discoveries; multi-generation Idea DNA tree exploration; optional soft Mood seed. |
| **Pass 11** | **Stage 5–7 — Forge (`MAKE IT`) & AI Creation Gateway** | Crystallize chosen discoveries into actionable build specs (1-line definition, MVP scope, non-goals, 1/3/7-day plan, Codex master handoff doc) via `/forge/:discoveryId` without ever polluting the core playground loop. |

---

## 4. Living Documentation Protocol (Every Pass)

At the close of every pass, before committing or handing off:
1. Write a concise pass report in `docs/PASS_<N>_<SLUG>_REPORT.md` (manifest, scope, architectural impact, verification commands & results, honest remaining issues).
2. Update [`docs/CURRENT_STATE.md`](./CURRENT_STATE.md) (commit hash, codebase map, dataset/test numbers, resolved & newly discovered debt).
3. Update [`docs/ROADMAP.md`](./ROADMAP.md) (mark pass ✅ Done with commit hash and report link; promote next pass).
4. Update [`README.md`](../README.md) status box if pass number, test count, or commands changed.
