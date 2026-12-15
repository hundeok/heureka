# HEUREKA — Pass 9B: Supabase Postgres 17 + pgvector Backend & Atom Refinery Report

- **Date**: 2026-12-14
- **Milestone**: **Stage 2 — Living World Complete (Repo-Ready Supabase Backend + 4-Stage Atom Refinery)**
- **Strict Analysis**: `flutter analyze --fatal-infos --fatal-warnings` → **0 issues**
- **Automated Tests**: **71/71** Flutter unit & widget tests passing across 8 suites (`flutter test`) + automated SQL RLS/pgvector/contract audit (`tool/verify_pass9b_contract.py` → PASSED)
- **Live Deploy Status**: **LIVE & VERIFIED** on Supabase Seoul (`ap-northeast-2`, project `heureka` / ref `gdgukbsomzavajjhdmkg`, `https://gdgukbsomzavajjhdmkg.supabase.co`). `supabase db advisors`: **No issues found**. Verified live `HTTP/2 200` on `v1-manifest`, `v1-packs`, `v1-expand` (`pgvector` + taste boost), and `HTTP 304 Not Modified` ETag short-circuit.

---

## 1. Delivered Backend & Client Components

### 1.1 Postgres 17 + `pgvector(768)` Migration (`supabase/migrations/20261214000001_living_universe_pgvector.sql`)
- Installs `vector` in `extensions` schema (`extensions.vector(768)`) with an **HNSW cosine-similarity index** (`idx_atoms_embedding_hnsw`).
- Creates 7 normalized tables with strict CHECK constraints mirroring Dart domain enums and explicit B-tree indexes on every foreign key:
  - Public catalog (read-only RLS `to anon, authenticated`, published rows only): `packs`, `world_events`, `atoms`, `atom_edges` (normalized unique pair per pack, zero self-loops), `discoveries` (bespoke mutations `jsonb`).
  - Private Refinery operations (RLS enabled, zero public policies/grants — `service_role` only): `refinery_runs`, `refinery_candidates`.
- Implements 2 `SECURITY INVOKER` + `set search_path = ''` RPCs:
  - `public.match_similar_atoms(...)` — sub-millisecond `pgvector` cosine search for deduplication and semantic retrieval.
  - `public.expand_atom_branch(...)` — combines graph edges, `pgvector` cosine neighbors, and `tasteWeights` category affinity boost.

### 1.2 Supabase Edge Functions (`supabase/functions/`)
- `v1-manifest/index.ts` — `GET /functions/v1/v1-manifest` with SHA-256 weak ETag (`304 Not Modified`), matching Flutter's `PackManifestParser` v2 schema.
- `v1-packs/index.ts` — `GET /functions/v1/v1-packs?id=<packId>` with ETag (`304 Not Modified`), emitting schema-v2 `UniversePack` JSON with computed `relatedAtomIds`.
- `v1-expand/index.ts` — `POST /functions/v1/v1-expand` running `expand_atom_branch` (`pgvector` + graph + taste boost), plus optional Gemini (`gemini-2.5-flash` + `text-embedding-004` + `pgvector >= 0.88` dedup) distillation whenever `GEMINI_API_KEY` is set in Supabase Secrets.
- `refinery-daily/index.ts` — 4-stage scheduled Atom Refinery (Ingest `refinery_candidates` → Distill → `pgvector >= 0.88` dedup & quality gate → Publish `pack_daily_YYYYMMDD` delta pack).
- Shared modules: `_shared/http.ts`, `_shared/supabase.ts` (pinned `npm:@supabase/supabase-js@2.49.4`), `_shared/embedding.ts` (Gemini embedding with deterministic 768-d FNV-1a feature fallback).

### 1.3 Deterministic Seed & Flutter Client Routing
- `tool/seed_supabase.py` → generates idempotent `supabase/seed.sql` seeding all 3 v2 packs (`pack_core_v2`, `pack_theme_nocturne`, `pack_event_museum_night`), 1 World Event (`event_museum_night`), 115 unique 768-d `pgvector` atoms, 327 edges, and 72 curated discoveries.
- `lib/core/config/live_universe_config.dart` — upgraded to accept `--dart-define=HEUREKA_SUPABASE_URL` & `--dart-define=HEUREKA_SUPABASE_PUBLISHABLE_KEY`, routing automatically to `/functions/v1/v1-manifest` and `/functions/v1/v1-expand` (verified in `test/living_world_sync_test.dart`).
- `supabase/README.md` — concise 4-step deploy & secret guide.

---

## 2. Verification Results

```bash
python3 tool/seed_supabase.py                 # 3 packs, 1 event, 115 768-d atoms, 327 edges, 72 discoveries
python3 tool/verify_pass9b_contract.py        # PASSED (7 RLS tables, 2 SECURITY INVOKER RPCs, HNSW, 4 Edge Functions)
dart format .                                 # 0 formatting issues
flutter analyze --fatal-infos --fatal-warnings # No issues found!
flutter test                                  # 71/71 passed across 8 suites
```
