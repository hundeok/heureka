-- HEUREKA Pass 14.1 — Bilingual Korean Columns for Live Daily Signals & Dynamic Atoms
-- Adds optional nullable Korean editorial copy columns to public.atoms and
-- public.discoveries so daily Gemini drops & dynamic expansions serve 100%
-- natural Korean alongside English at zero extra API cost.

alter table public.atoms
  add column if not exists label_ko text,
  add column if not exists summary_ko text;

alter table public.discoveries
  add column if not exists title_ko text,
  add column if not exists pitch_ko text,
  add column if not exists why_it_works_ko text,
  add column if not exists possible_forms_ko text[] not null default '{}';
