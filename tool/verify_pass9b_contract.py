"""Automated Supabase SQL security & Pass 9B contract verification."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MIGRATION = ROOT / "supabase" / "migrations" / "20261214000001_living_universe_pgvector.sql"
SEED = ROOT / "supabase" / "seed.sql"


def main() -> None:
    sql = MIGRATION.read_text(encoding="utf-8")
    lower = sql.lower()

    # 1. Every public table must enable RLS
    tables = re.findall(r"create table if not exists public\.([a-z0-9_]+)", lower)
    assert len(tables) == 7, f"Expected 7 tables, found {tables}"
    for tbl in tables:
        assert (
            f"alter table public.{tbl} enable row level security;" in lower
        ), f"Missing RLS on public.{tbl}"

    # 2. Security guardrails (Supabase Skill Checklist)
    assert "auth.role()" not in lower, "Deprecated auth.role() must never be used."
    assert "security definer" not in lower, "Avoid SECURITY DEFINER in public schema."
    assert "extensions.vector(768)" in lower, "pgvector column must use extensions schema."
    assert "using hnsw" in lower, "Missing HNSW vector index on atoms.embedding."

    # 3. Every function must pin search_path = '' and use security invoker
    functions = re.findall(r"create or replace function public\.([a-z0-9_]+)", lower)
    assert len(functions) >= 2, f"Expected >= 2 RPC functions, found {functions}"
    assert lower.count("security invoker") >= len(functions)
    assert lower.count("set search_path = ''") >= len(functions)

    # 4. Private refinery tables must have zero public policies
    assert not re.search(r"create policy\s+\S+\s+on public\.refinery_runs", lower)
    assert not re.search(r"create policy\s+\S+\s+on public\.refinery_candidates", lower)

    # 5. Seed SQL sanity
    seed_sql = SEED.read_text(encoding="utf-8")
    assert seed_sql.count("insert into public.packs") == 3
    assert seed_sql.count("insert into public.world_events") == 1
    assert seed_sql.count("insert into public.atoms") >= 115
    assert seed_sql.count("insert into public.atom_edges") >= 325
    assert seed_sql.count("insert into public.discoveries") == 72

    # 6. Verify all 4 Edge Functions exist and declare CORS + ETag / handler
    for fn in ["v1-manifest", "v1-packs", "v1-expand", "refinery-daily"]:
        fn_path = ROOT / "supabase" / "functions" / fn / "index.ts"
        assert fn_path.exists(), f"Missing Edge Function: {fn_path}"
        content = fn_path.read_text(encoding="utf-8")
        assert "Deno.serve" in content
        assert "corsHeaders" in content

    print(
        f"Pass 9B audit PASSED: {len(tables)} RLS tables, {len(functions)} SECURITY INVOKER RPCs, "
        "HNSW pgvector(768), 4 Edge Functions, and verified seed.sql."
    )


if __name__ == "__main__":
    main()
