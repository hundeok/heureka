-- HEUREKA Stage 2 — Living World Postgres 17 + pgvector Schema
-- Aligned with Blueprint §10/§12/§21 and Supabase Postgres Best Practices.

create extension if not exists vector with schema extensions;

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Universe Packs (core, theme, daily delta, world event delta)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.packs (
  id text primary key,
  name text not null check (length(trim(name)) > 0),
  description text not null check (length(trim(description)) > 0),
  version text not null check (length(trim(version)) > 0),
  schema_version integer not null default 2 check (schema_version between 1 and 2),
  kind text not null check (kind in ('core', 'theme', 'daily', 'event')),
  target_base_pack_id text references public.packs (id) on delete set null,
  is_published boolean not null default false,
  is_default boolean not null default false,
  etag text not null default '',
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_packs_target_base_pack_id
  on public.packs (target_base_pack_id)
  where target_base_pack_id is not null;

create index if not exists idx_packs_published_kind
  on public.packs (kind, published_at desc)
  where is_published = true;

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. World Events (Blueprint §12: Museum Night, Future Signal, Deep Time, Chaos)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.world_events (
  id text primary key,
  title text not null check (length(trim(title)) > 0),
  subtitle text not null check (length(trim(subtitle)) > 0),
  pack_id text not null references public.packs (id) on delete cascade,
  kind text not null check (
    kind in ('museumNight', 'futureSignal', 'deepTime', 'chaos', 'dailyDrop')
  ),
  starts_at timestamptz,
  ends_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint world_events_window_valid check (
    starts_at is null or ends_at is null or ends_at > starts_at
  )
);

create index if not exists idx_world_events_pack_id
  on public.world_events (pack_id);

create index if not exists idx_world_events_active_window
  on public.world_events (is_active, starts_at, ends_at)
  where is_active = true;

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Idea Atoms + pgvector(768) embeddings for semantic dedup & expansion
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.atoms (
  id text primary key,
  pack_id text not null references public.packs (id) on delete cascade,
  label text not null check (length(trim(label)) > 0),
  summary text not null check (length(trim(summary)) > 0),
  category text not null check (
    category in (
      'concept',
      'desire',
      'problem',
      'mechanism',
      'technology',
      'worldview',
      'emotion',
      'visualMotif',
      'medium',
      'businessModel',
      'constraint'
    )
  ),
  rarity text not null check (rarity in ('common', 'rare', 'legendary')),
  source_name text not null check (length(trim(source_name)) > 0),
  source_url text not null default '',
  tags text[] not null default '{}',
  novelty double precision not null check (novelty >= 0 and novelty <= 1),
  embedding extensions.vector(768),
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_atoms_pack_id
  on public.atoms (pack_id);

create index if not exists idx_atoms_category_published
  on public.atoms (category)
  where is_published = true;

create index if not exists idx_atoms_embedding_hnsw
  on public.atoms
  using hnsw (embedding extensions.vector_cosine_ops)
  where embedding is not null;

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Semantic Graph Edges (normalized pair uniqueness, zero self-edges)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.atom_edges (
  id bigint generated always as identity primary key,
  pack_id text not null references public.packs (id) on delete cascade,
  source_atom_id text not null references public.atoms (id) on delete cascade,
  target_atom_id text not null references public.atoms (id) on delete cascade,
  type text not null check (
    type in (
      'related',
      'enables',
      'contrasts',
      'resembles',
      'solves',
      'amplifies',
      'transforms',
      'reflects'
    )
  ),
  directionality text not null default 'directed' check (
    directionality in ('directed', 'bidirectional')
  ),
  weight double precision not null check (weight >= 0 and weight <= 1),
  created_at timestamptz not null default now(),
  constraint atom_edges_no_self_loop check (source_atom_id <> target_atom_id)
);

create unique index if not exists idx_atom_edges_unique_pair_per_pack
  on public.atom_edges (
    pack_id,
    least(source_atom_id, target_atom_id),
    greatest(source_atom_id, target_atom_id)
  );

create index if not exists idx_atom_edges_pack_id
  on public.atom_edges (pack_id);

create index if not exists idx_atom_edges_source_weight
  on public.atom_edges (source_atom_id, weight desc);

create index if not exists idx_atom_edges_target_weight
  on public.atom_edges (target_atom_id, weight desc);

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Curated & Refined Discoveries (with bespoke mutations JSONB)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.discoveries (
  id text primary key,
  pack_id text not null references public.packs (id) on delete cascade,
  atom_a_id text not null references public.atoms (id) on delete cascade,
  atom_b_id text not null references public.atoms (id) on delete cascade,
  title text not null check (length(trim(title)) > 0),
  pitch text not null check (length(trim(pitch)) > 0),
  why_it_works text not null check (length(trim(why_it_works)) > 0),
  tags text[] not null default '{}',
  possible_forms text[] not null default '{}',
  novelty_score double precision not null check (novelty_score >= 0 and novelty_score <= 1),
  feasibility_score double precision not null check (feasibility_score >= 0 and feasibility_score <= 1),
  origin_type text not null default 'curated' check (
    origin_type in ('curated', 'synthesized', 'mutated')
  ),
  mutations jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  constraint discoveries_distinct_atoms check (atom_a_id <> atom_b_id)
);

create unique index if not exists idx_discoveries_unique_pair_per_pack
  on public.discoveries (
    pack_id,
    least(atom_a_id, atom_b_id),
    greatest(atom_a_id, atom_b_id)
  );

create index if not exists idx_discoveries_pack_id
  on public.discoveries (pack_id);

create index if not exists idx_discoveries_atom_a_id
  on public.discoveries (atom_a_id);

create index if not exists idx_discoveries_atom_b_id
  on public.discoveries (atom_b_id);

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. Private 4-Stage Atom Refinery Pipeline Tables (service_role only)
-- ─────────────────────────────────────────────────────────────────────────────
create table if not exists public.refinery_runs (
  id bigint generated always as identity primary key,
  run_key text not null unique,
  status text not null check (status in ('running', 'completed', 'failed')),
  ingested_count integer not null default 0,
  dedup_rejected_count integer not null default 0,
  published_atom_count integer not null default 0,
  emitted_pack_id text references public.packs (id) on delete set null,
  notes text,
  started_at timestamptz not null default now(),
  completed_at timestamptz
);

create index if not exists idx_refinery_runs_emitted_pack_id
  on public.refinery_runs (emitted_pack_id)
  where emitted_pack_id is not null;

create table if not exists public.refinery_candidates (
  id bigint generated always as identity primary key,
  source_channel text not null check (length(trim(source_channel)) > 0),
  raw_title text not null check (length(trim(raw_title)) > 0),
  raw_excerpt text not null,
  source_url text not null default '',
  distilled_atom jsonb,
  embedding extensions.vector(768),
  status text not null default 'queued' check (
    status in ('queued', 'distilled', 'duplicate', 'rejected', 'published')
  ),
  rejection_reason text,
  created_at timestamptz not null default now(),
  processed_at timestamptz
);

create index if not exists idx_refinery_candidates_status
  on public.refinery_candidates (status, created_at asc)
  where status in ('queued', 'distilled');

-- ─────────────────────────────────────────────────────────────────────────────
-- 7. Row Level Security (RLS enabled on EVERY table in public)
-- ─────────────────────────────────────────────────────────────────────────────
alter table public.packs enable row level security;
alter table public.world_events enable row level security;
alter table public.atoms enable row level security;
alter table public.atom_edges enable row level security;
alter table public.discoveries enable row level security;
alter table public.refinery_runs enable row level security;
alter table public.refinery_candidates enable row level security;

-- Public read-only access to published Living Universe catalog
create policy packs_public_read on public.packs
  for select
  to anon, authenticated
  using (is_published = true);

create policy world_events_public_read on public.world_events
  for select
  to anon, authenticated
  using (
    is_active = true
    and exists (
      select 1
      from public.packs p
      where p.id = world_events.pack_id
        and p.is_published = true
    )
  );

create policy atoms_public_read on public.atoms
  for select
  to anon, authenticated
  using (
    is_published = true
    and exists (
      select 1
      from public.packs p
      where p.id = atoms.pack_id
        and p.is_published = true
    )
  );

create policy atom_edges_public_read on public.atom_edges
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.packs p
      where p.id = atom_edges.pack_id
        and p.is_published = true
    )
  );

create policy discoveries_public_read on public.discoveries
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.packs p
      where p.id = discoveries.pack_id
        and p.is_published = true
    )
  );

-- Explicit read grants for Data API / Edge Function anon queries
grant select on public.packs, public.world_events, public.atoms, public.atom_edges, public.discoveries
  to anon, authenticated;

-- refinery_runs and refinery_candidates intentionally have NO anon/authenticated
-- policies or grants; only service_role (Edge Functions / scheduled refinery) accesses them.

-- ─────────────────────────────────────────────────────────────────────────────
-- 8. pgvector Semantic Search & Deep-Branch Expansion RPCs (SECURITY INVOKER)
-- ─────────────────────────────────────────────────────────────────────────────
create or replace function public.match_similar_atoms(
  p_query_embedding extensions.vector(768),
  p_match_threshold double precision default 0.55,
  p_match_count integer default 6,
  p_exclude_ids text[] default '{}'
)
returns table (
  id text,
  pack_id text,
  label text,
  summary text,
  category text,
  rarity text,
  source_name text,
  source_url text,
  tags text[],
  novelty double precision,
  similarity double precision
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    a.id,
    a.pack_id,
    a.label,
    a.summary,
    a.category,
    a.rarity,
    a.source_name,
    a.source_url,
    a.tags,
    a.novelty,
    1 - (a.embedding operator(extensions.<=>) p_query_embedding) as similarity
  from public.atoms a
  where a.is_published = true
    and a.embedding is not null
    and not (a.id = any(p_exclude_ids))
    and 1 - (a.embedding operator(extensions.<=>) p_query_embedding) >= p_match_threshold
  order by a.embedding operator(extensions.<=>) p_query_embedding asc
  limit greatest(1, least(p_match_count, 20));
$$;

create or replace function public.expand_atom_branch(
  p_source_atom_id text,
  p_exclude_ids text[] default '{}',
  p_preferred_categories text[] default '{}',
  p_limit integer default 2
)
returns table (
  id text,
  pack_id text,
  label text,
  summary text,
  category text,
  rarity text,
  source_name text,
  source_url text,
  tags text[],
  novelty double precision,
  relation_type text,
  score double precision
)
language sql
stable
security invoker
set search_path = ''
as $$
  with source_atom as (
    select a.id, a.embedding, a.category
    from public.atoms a
    where a.id = p_source_atom_id
    limit 1
  ),
  graph_neighbors as (
    select
      case
        when e.source_atom_id = p_source_atom_id then e.target_atom_id
        else e.source_atom_id
      end as candidate_id,
      e.type as relation_type,
      e.weight as base_score
    from public.atom_edges e
    where (
        e.source_atom_id = p_source_atom_id
        or (e.target_atom_id = p_source_atom_id and e.directionality = 'bidirectional')
      )
  ),
  vector_neighbors as (
    select
      a.id as candidate_id,
      case
        when a.category = s.category then 'resembles'
        else 'enables'
      end as relation_type,
      (1 - (a.embedding operator(extensions.<=>) s.embedding)) * 0.85 as base_score
    from public.atoms a
    cross join source_atom s
    where s.embedding is not null
      and a.embedding is not null
      and a.is_published = true
      and a.id <> p_source_atom_id
      and not (a.id = any(p_exclude_ids))
    order by a.embedding operator(extensions.<=>) s.embedding asc
    limit 16
  ),
  combined as (
    select candidate_id, relation_type, base_score from graph_neighbors
    union all
    select candidate_id, relation_type, base_score from vector_neighbors
  ),
  ranked as (
    select distinct on (c.candidate_id)
      c.candidate_id,
      c.relation_type,
      c.base_score
        + case
            when array_length(p_preferred_categories, 1) > 0
              and a.category = any(p_preferred_categories)
            then 0.12
            else 0.0
          end as final_score
    from combined c
    join public.atoms a on a.id = c.candidate_id
    where a.is_published = true
      and a.id <> p_source_atom_id
      and not (a.id = any(p_exclude_ids))
    order by c.candidate_id, c.base_score desc
  )
  select
    a.id,
    a.pack_id,
    a.label,
    a.summary,
    a.category,
    a.rarity,
    a.source_name,
    a.source_url,
    a.tags,
    a.novelty,
    r.relation_type,
    least(1.0, greatest(0.1, r.final_score)) as score
  from ranked r
  join public.atoms a on a.id = r.candidate_id
  order by r.final_score desc, a.novelty desc
  limit greatest(1, least(p_limit, 6));
$$;
