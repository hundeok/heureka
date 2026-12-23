# HEUREKA

> **Play First, Produce Later.**
>
> A living universe where ideas collide — a mobile-first creativity game built with Flutter.

HEUREKA turns fragments of human desire, technology, culture, science, and design into floating **Idea Clouds**. Instead of asking you to write prompts or manage tasks, you simply wander, touch to expand related thoughts, drag and collide clouds to spark unexpected discoveries, and keep the ones worth building in your **Constellation**.

---

## Current Status

| Field | Value |
| :--- | :--- |
| **Latest Completed Pass** | Pass 14 — 1.0 Complete RC (Bilingual EN/KO, Auto Daily Signal Pill, 20-Cloud Balance, Cached 0-Won `v1-fuse` AI & Sleek Settings) |
| **Stage** | **1.0 Complete Release Candidate Ready · Live 0-Won AI Living World · Bilingual EN/KO** |
| **Live Backend** | Seoul (`ap-northeast-2`) Supabase Postgres 17 + `pgvector(768)` (`gdgukbsomzavajjhdmkg`, 5 Edge Functions incl. cached `v1-fuse`, 0 advisor issues) + daily `06:00 KST` Gemini 3.5 Flash-Lite / `batchEmbedContents` Cloud Scheduler |
| **Bundled Dataset** | `assets/data/pack_manifest.json` (v2) → 4 packs + 1 World Event + `assets/data/l10n_ko.json` (115 atoms / 72 discoveries / 216 mutations in EN & KO) + 5 Sky WAV chimes (`assets/audio/`) |
| **Persistence** | Drift SQLite (`schemaVersion = 4`, incl. persisted 60/25/15 `TasteSnapshot`, `SkyMood`, locale, onboarding state) + Live Supabase Postgres 17 & `pgvector(768)` |
| **Static Analysis & Tests** | `flutter analyze --fatal-infos --fatal-warnings` (0 issues) · 101 unit/widget tests across 13 suites + live EN/KO iPhone 16 Pro E2E QA + Pass 9B SQL contract audit |

---

## Documentation Map (3-Minute Catch-Up Order)

If you are opening this repository fresh (human or AI agent), read these **4 core documents** in order:

1. **[`docs/CURRENT_STATE.md`](./docs/CURRENT_STATE.md)** *(Living)* — Exact codebase map, verified invariants, dataset/test numbers, and honest list of known limitations.
2. **[`docs/ROADMAP.md`](./docs/ROADMAP.md)** *(Living)* — Complete Pass 0–11+ roadmap, active pass scope, and living-doc update protocol.
3. **[`docs/ARCHITECTURE_DIRECTIVE.md`](./docs/ARCHITECTURE_DIRECTIVE.md)** — Non-negotiable engineering boundaries (Riverpod↔Simulation split, pure `CustomPainter`, banned legacy packages, Drift migration rules).
4. **[`docs/PRODUCT_BLUEPRINT.md`](./docs/PRODUCT_BLUEPRINT.md)** — Full product vision, core loop, combination grammar (§10), anti-goals (§25), and Stage 1–7 expansion thesis.

### Historical Pass Reports (Immutable Audit Trail)
- Pass 0: [`docs/CODEX_TAKEOVER_AUDIT.md`](./docs/CODEX_TAKEOVER_AUDIT.md)
- Pass 1: [`docs/CODEX_CORE_INTEGRITY_REPORT.md`](./docs/CODEX_CORE_INTEGRITY_REPORT.md)
- Pass 2: [`docs/CODEX_INTERACTION_POLISH_REPORT.md`](./docs/CODEX_INTERACTION_POLISH_REPORT.md)
- Pass 3: [`docs/CODEX_VISUAL_UX_POLISH_REPORT.md`](./docs/CODEX_VISUAL_UX_POLISH_REPORT.md)
- Pass 4: [`docs/CODEX_VISUAL_REFINEMENT_REPORT.md`](./docs/CODEX_VISUAL_REFINEMENT_REPORT.md)
- Pass 5: [`docs/CODEX_SPATIAL_ENGINE_V2_REPORT.md`](./docs/CODEX_SPATIAL_ENGINE_V2_REPORT.md)
- Pass 6: [`docs/PASS_6_DATA_ARCHITECTURE_V2_REPORT.md`](./docs/PASS_6_DATA_ARCHITECTURE_V2_REPORT.md)
- Pass 7: [`docs/PASS_7_CORE_LOOP_COMPLETION_REPORT.md`](./docs/PASS_7_CORE_LOOP_COMPLETION_REPORT.md)
- Pass 8: [`docs/PASS_8_PRODUCTIZATION_POLISH_REPORT.md`](./docs/PASS_8_PRODUCTIZATION_POLISH_REPORT.md)
- Pass 9A: [`docs/PASS_9A_LIVING_WORLD_SYNC_REPORT.md`](./docs/PASS_9A_LIVING_WORLD_SYNC_REPORT.md)
- Pass 9B: [`docs/PASS_9B_SUPABASE_REFINERY_REPORT.md`](./docs/PASS_9B_SUPABASE_REFINERY_REPORT.md)
- Pass 10: [`docs/PASS_10_PERSONAL_UNIVERSE_REPORT.md`](./docs/PASS_10_PERSONAL_UNIVERSE_REPORT.md)
- Pass 11: [`docs/PASS_11_FORGE_CREATION_GATEWAY_REPORT.md`](./docs/PASS_11_FORGE_CREATION_GATEWAY_REPORT.md)
- Pass 12: [`docs/PASS_12_SENSORY_POLISH_REPORT.md`](./docs/PASS_12_SENSORY_POLISH_REPORT.md)
- Pass 13: [`docs/PASS_13_TESTFLIGHT_DISTRIBUTION_REPORT.md`](./docs/PASS_13_TESTFLIGHT_DISTRIBUTION_REPORT.md)
- Visual snapshots: `docs/screenshots/`

---

## Quick Start

### Prerequisites
- Flutter SDK (`dart >= 3.12.0 < 4.0.0`, tested with Flutter 3.32.x)
- Xcode & iOS Simulator (for iOS runs)

### Setup & Verification
```bash
# Install dependencies
flutter pub get

# Regenerate Drift database code (after any table/schema edits)
dart run build_runner build --delete-conflicting-outputs

# Static analysis & full test suite
flutter analyze
flutter test
```

### Run on iOS Simulator
```bash
open -a Simulator
flutter run
```

---

## Core Tech Stack & Guardrails

- **Use**: Flutter + Material 3, manual `flutter_riverpod` providers, `go_router`, `drift` local SQLite, single `CustomPainter` (`UniversePainter`), lightweight custom fixed-step simulation (`UniverseSimulation`), manual immutable domain entities (`Equatable` + `copyWith`), Feature-first Clean Architecture.
- **Never Introduce**: Flame, Forge2D, `glassmorphism`, `vibration`, client-side LLM/Gemini SDKs, per-frame Riverpod emissions, per-cloud `Positioned` widgets, or `paint()` state mutations.
