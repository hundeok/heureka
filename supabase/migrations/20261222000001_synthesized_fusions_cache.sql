-- Pass 14: Permanent server-side cache for live Gen 2+ / uncurated collision
-- syntheses (`POST /functions/v1/v1-fuse`) powered by free-tier Gemini 3.5.
-- Identical combinations hit Postgres in ~40ms with zero repeat LLM cost.

create table if not exists public.synthesized_fusions (
  cache_key text primary key,
  language text not null default 'en' check (language in ('en', 'ko')),
  generation smallint not null default 2 check (generation >= 1 and generation <= 20),
  ingredients text[] not null default '{}',
  title text not null,
  pitch text not null,
  why_it_works text not null,
  possible_forms text[] not null default '{}',
  tags text[] not null default '{}',
  model_used text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_synthesized_fusions_created_at
  on public.synthesized_fusions (created_at desc);

alter table public.synthesized_fusions enable row level security;

drop policy if exists "Public can read synthesized fusions" on public.synthesized_fusions;
create policy "Public can read synthesized fusions"
  on public.synthesized_fusions
  for select
  to anon, authenticated
  using (true);
