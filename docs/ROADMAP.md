# HEUREKA — Master Roadmap & Pass Tracker

> **Living Document**: Update this tracker at the end of every pass.
> Every completed pass must produce a report (`docs/PASS_<N>_<NAME>_REPORT.md` or historical `docs/CODEX_*_REPORT.md`), update [`CURRENT_STATE.md`](./CURRENT_STATE.md), and keep `flutter analyze --fatal-infos --fatal-warnings` + `flutter test` 100% green.

---

## 1. Completed Passes (Stage 1 Local MVP + Stage 2 Phase 9A)

| Pass | Name | Status | Commit | Summary & Report |
| :--- | :--- | :---: | :---: | :--- |
| **Pass 0** | Audited Baseline | ✅ Done | `d5e5219` | Purged Flame/Forge2D/AI SDK prototype; established audited clean Flutter baseline. ([Audit](./CODEX_TAKEOVER_AUDIT.md)) |
| **Pass 1** | Core Integrity | ✅ Done | `6379c93` | O(1) directional graph index, runtime pack validation, intentional collision + pair cooldown, Drift v1→v2 persistence, vertical-slice test. ([Report](./CODEX_CORE_INTEGRITY_REPORT.md)) |
| **Pass 2** | Interaction Polish | ✅ Done | `8bc2a33` | Centralized `InteractionTuning`, release damping/deadzone/cap, 240ms fusion delay, success/fail pulses, haptics, profile probe. ([Report](./CODEX_INTERACTION_POLISH_REPORT.md)) |
| **Pass 3** | Visual / UX Polish | ✅ Done | `3ce0f29` | Editorial Sky identity (`HeurekaTokens`, `UniverseThemeData.sky`), redesigned `DiscoverySheet`, `ConstellationPage`, branded loading/error states. ([Report](./CODEX_VISUAL_UX_POLISH_REPORT.md)) |
| **Pass 4** | Visual Refinement | ✅ Done | `aaad0d1` | Procedural 5-lobe asymmetric clouds, removed per-path blur (27ms → 2–4ms iPad raster), adaptive initial layout, atmospheric Constellation capsule. ([Report](./CODEX_VISUAL_REFINEMENT_REPORT.md)) |
| **Pass 5** | Physics / Spatial Engine V2 | ✅ Done | `61239b5` | Removed center collapse; bounded BFS cluster anchors, degree-normalized attraction, `SpatialGrid`, `1/120s` fixed timestep, Sleep/Wake, 42 tests green. ([Report](./CODEX_SPATIAL_ENGINE_V2_REPORT.md)) |
| **Pass 6** | Data Architecture v2 | ✅ Done | `143ea9b` | Strict zero-lint analyzer (`--fatal-infos --fatal-warnings`), 3-pack manifest (`pack_core_v2` 80/236/50 + `pack_theme_nocturne` 24/64/16 + legacy v1; 100% reachable), 198 bespoke mutations, category-aware 2-tier `CollisionGrammarResolver` (3,160-pair verified), modular parsers + in-flight dedup, indexed Drift v3, 40-body sim proof, 54 tests green. ([Report](./PASS_6_DATA_ARCHITECTURE_V2_REPORT.md)) |
| **Pass 7** | Core Loop Completion & Living Window | ✅ Done | `386bf1d` | In-sheet Mutation stack + Idea DNA evolution, recursive Discovery Clouds (`Send to Sky` → Gen 2+ collisions), Living Sliding Window evaporation (24 phone / 40 tablet), physics safe-area walls, `ConstellationDetailSheet`, `Hold — Keep` atom orbit + Kept Clouds tab, on-device `UserTasteTracker` (60/25/15), unified `FeedbackService`, 59 tests green. ([Report](./PASS_7_CORE_LOOP_COMPLETION_REPORT.md)) |
| **Pass 8** | Spatial & Productization Polish | ✅ Done | `b98b1d7` | Wide-label horizontal cloud bounds (`visualHalfWidth`) + sleeping neighbor-push fix, idle repaint conservation (`hasActiveMotion`), editorial `SettingsPage` (live pack switcher, Haptics/Sound, Refresh the Sky), native modal tap-outside & swipe-down dismiss, scoped `createAppRouter()`, branded Sky icons & native splash, 62 tests + live iPhone 16 Pro QA green. ([Report](./PASS_8_PRODUCTIZATION_POLISH_REPORT.md)) |
| **Pass 9A** | Living World Sync Engine & World Events | ✅ Done | `b225c84` | `dio` ETag (`304`) remote manifest/delta-pack sync, Drift v4 `CachedRemotePacks` & `SyncStates` (lossless `v1→v4`/`v2→v4`/`v3→v4`), `O(N+E)` `UniversePackMerger`, zero-dead-end 2-hop + `POST /v1/expand` `RemoteDeepBranchExpander`, first playable Blueprint §12 World Event delta pack (*Museum Night*: 12 atoms / 27 edges / 6 discoveries / 18 bespoke mutations), Settings World Events toggle & Sky indicator pill, 70 unit/widget tests + live iPhone 16 Pro QA green. ([Report](./PASS_9A_LIVING_WORLD_SYNC_REPORT.md)) |
| **Pass 9B** | Supabase `pgvector` Backend & Atom Refinery | ✅ Done | `3eb3beb` | Live Seoul (`ap-northeast-2`) Supabase project (`gdgukbsomzavajjhdmkg`): Postgres 17 + `extensions.vector(768)` HNSW index, 7 RLS tables (0 advisor issues), `match_similar_atoms` & `expand_atom_branch` (`SECURITY INVOKER`) RPCs, 4 live Edge Functions (`v1-manifest` 200/304, `v1-packs`, `v1-expand`, `refinery-daily`), deterministic 768-d `seed.sql` (115 atoms / 327 edges / 72 discoveries), `LiveUniverseConfig` Supabase routing. ([Report](./PASS_9B_SUPABASE_REFINERY_REPORT.md)) |
| **Pass 10** | Personal Universe & Spatial Constellation Map | ✅ Done | `bf1c924` | Drift-persisted 60/25/15 `TasteSnapshot` + 5 soft `SkyMood` seeds (`Open Sky`, `Playful`, `Quiet`, `Inventive`, `Strange`), interactive 60fps `ConstellationMapView` Star Map (`ConstellationMapLayout` with golden Idea DNA links & cerulean kinship filaments), multi-generation `getLineageFamily` interactive branch tree inside `ConstellationDetailSheet`, Settings taste resonance & reset, 75 unit/widget tests + live iPhone 16 Pro QA green. ([Report](./PASS_10_PERSONAL_UNIVERSE_REPORT.md)) |
| **Pass 11** | Forge (`MAKE IT`) & AI Creation Gateway | ✅ Done | `4360e8b` | Replaced final `PlaceholderPage` with `/forge/:discoveryId` `ForgePage` workspace: 4 `ForgeBuildMode`s, deterministic `ForgeSpecSynthesizer` (1-line definition, validation question, MVP scope, explicit non-goals, 1/3/7-day plan, mutation & feasibility adaptation), one-tap `Copy Master Build Spec` Markdown handoff gateway, accessible exclusively via Constellation (`Make It · Open Forge`), 76 unit/widget tests + live iPhone 16 Pro QA green. ([Report](./PASS_11_FORGE_CREATION_GATEWAY_REPORT.md)) |
| **Pass 11.5** | Automated 0-Won Gemini Living World Live Ops | ✅ Done | `1bfd913` | Provisioned billing-unlinked `heureka-free` (`neon-equinox-517807-f7`) Gemini Free Tier (`gemini-3.5-flash-lite` + fallback chain + single-call `gemini-embedding-001:batchEmbedContents` 768-d = **2 Gemini calls/day**), zero-auth HN/Wikipedia/arXiv ingest, KST calendar naming, strict omitted/URL noise guards, 7d/30d/90d retention housekeeping, GCP Cloud Scheduler `heureka-daily-refinery` (`0 6 * * * Asia/Seoul`, verified over 2 consecutive unattended days with 0 errors), and ₩10,000 GCP budget safety alert. ([Backend Guide](../supabase/README.md)) |
| **Pass 12** | Sensory Polish, Onboarding & Shareable Sky Cards | ✅ Done | `13e5321` / `800bdaa` | Synthesized 5 bespoke Sky harmonic WAV chimes (`assets/audio/`, 145 KB), native iOS `AVAudioSession(.ambient)` + iPad-safe `UIActivityViewController` & Android `SoundPool` bridges (0 new pub/CocoaPods deps), non-blocking 2-beat `SkyOnboardingOverlay` + `Replay Sky Guide` in Settings, responsive 4:5 `SkyShareCardSheet` high-DPI PNG poster export, plus live playtest polish (`800bdaa`: synced manifest invalidation on `304`/hydrate, sticky sheet action footers, seamless synthesis halo), 83 unit/widget tests across 11 suites + live iPhone 16 Pro E2E QA green. ([Report](./PASS_12_SENSORY_POLISH_REPORT.md)) |
| **Pass 13** | Real Device, Store Compliance & TestFlight Beta #1 | ✅ Done | *(ready to commit)* | Registered `HEUREKA: Idea Sky` (`com.heureka.heureka`, Apple ID `6849515806`, Team `S4P788X68K`), added `PrivacyInfo.xcprivacy` + `ITSAppUsesNonExemptEncryption = false` + `1.0.0+1`, Android `FileProvider` PNG poster share parity, `ios/ExportOptions.plist` & one-command `tool/build_ios_release.sh --upload`, built signed `25.2 MB` Release IPA connected to Seoul Supabase, and uploaded **TestFlight Beta #1** (`** EXPORT SUCCEEDED **`). ([Report](./PASS_13_TESTFLIGHT_DISTRIBUTION_REPORT.md)) |

---

## 2. Post-Beta Growth Roadmap (Pass 14–15)

All Blueprint Stages 1–7 ([`PRODUCT_BLUEPRINT.md`](./PRODUCT_BLUEPRINT.md)), automated 0-won Gemini Living World operations, Pass 12 sensory polish, and **TestFlight Beta #1 (`1.0.0+1`)** are live. Next optional growth milestones:

| Pass | Milestone | Scope |
| :--- | :--- | :--- |
| **Pass 14** | Cloud Account & Constellation Sync *(Optional)* | Anonymous → Apple/Google sign-in via Supabase Auth; bidirectional Drift ↔ Supabase RLS sync for saved discoveries, lineages, kept clouds, and `TasteSnapshot`. |
| **Pass 15** | Pro Monetization & Live AI Forge *(Scale)* | Free forever core play + Daily Signal + local Forge; optional Pro tier (RevenueCat) unlocking themed universe packs and live AI-tailored Forge blueprints powered by the reserved ₩13,436/mo GCP Vertex AI credit. |

---

## 3. Living Documentation Protocol (Every Pass)

At the close of every pass, before committing or handing off:
1. Write a concise pass report in `docs/PASS_<N>_<SLUG>_REPORT.md` (manifest, scope, architectural impact, verification commands & results, honest remaining issues).
2. Update [`docs/CURRENT_STATE.md`](./CURRENT_STATE.md) (commit hash, codebase map, dataset/test numbers, resolved & newly discovered debt).
3. Update [`docs/ROADMAP.md`](./ROADMAP.md) (mark pass ✅ Done with commit hash and report link; promote next pass).
4. Update [`README.md`](../README.md) status box if pass number, test count, or commands changed.
