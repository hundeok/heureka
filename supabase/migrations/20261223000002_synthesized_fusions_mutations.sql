-- HEUREKA Pass 14.2 — Cache bespoke AI mutations inside synthesized_fusions
-- Enables 0ms instant, 100% genuine AI mutations (smaller/game/stranger) from
-- the same single v1-fuse call with zero repeat LLM cost.

alter table public.synthesized_fusions
  add column if not exists mutations jsonb not null default '[]'::jsonb;
