import {
  generateAtomEmbedding,
  toPgVectorLiteral,
} from "../_shared/embedding.ts";
import { corsHeaders, jsonError } from "../_shared/http.ts";
import { createServiceClient } from "../_shared/supabase.ts";

interface CandidateRow {
  id: number;
  source_channel: string;
  raw_title: string;
  raw_excerpt: string;
  source_url: string;
}

const VALID_CATEGORIES = new Set([
  "concept",
  "desire",
  "problem",
  "mechanism",
  "technology",
  "worldview",
  "emotion",
  "visualMotif",
  "medium",
  "businessModel",
  "constraint",
]);

/**
 * 4-Stage Atom Refinery (Scheduled Daily Delta Pack Job):
 *   Stage 1: Ingest queued candidates from `public.refinery_candidates`
 *   Stage 2: Distill into crisp 1–3 word Idea Atoms (Gemini when secret is set,
 *            or deterministic editorial distiller fallback)
 *   Stage 3: pgvector cosine deduplication (>= 0.88 rejected) & quality gate
 *   Stage 4: Emit & publish versioned daily delta pack (`pack_daily_YYYYMMDD`)
 *            ready for ETag manifest sync by all Flutter clients.
 */
Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonError(405, "Method not allowed. Use POST.");
  }

  const expectedSecret = Deno.env.get("REFINERY_CRON_SECRET")?.trim();
  const providedSecret = req.headers.get("x-refinery-secret")?.trim();
  if (expectedSecret && providedSecret !== expectedSecret) {
    return jsonError(401, "Unauthorized refinery trigger.");
  }

  const supabase = createServiceClient();
  const today = new Date().toISOString().slice(0, 10).replace(/-/g, "");
  const runKey = `daily_${today}_${crypto.randomUUID().slice(0, 8)}`;

  const { data: runRow, error: runErr } = await supabase
    .from("refinery_runs")
    .insert({ run_key: runKey, status: "running" })
    .select("id")
    .single();
  if (runErr || !runRow) {
    return jsonError(500, runErr?.message ?? "Could not start refinery run.");
  }

  try {
    // Stage 1: Fetch queued raw candidates
    const { data: queued, error: queueErr } = await supabase
      .from("refinery_candidates")
      .select("id, source_channel, raw_title, raw_excerpt, source_url")
      .eq("status", "queued")
      .order("created_at", { ascending: true })
      .limit(12);
    if (queueErr) throw queueErr;

    const candidates = (queued ?? []) as CandidateRow[];
    if (candidates.length === 0) {
      await supabase
        .from("refinery_runs")
        .update({
          status: "completed",
          notes: "No queued candidates to refine.",
          completed_at: new Date().toISOString(),
        })
        .eq("id", runRow.id);
      return new Response(
        JSON.stringify({ runKey, status: "completed", publishedAtoms: 0 }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const packId = `pack_daily_${today}`;
    let dedupRejected = 0;
    const acceptedAtoms: Array<{
      candidateId: number;
      id: string;
      label: string;
      summary: string;
      category: string;
      rarity: string;
      sourceName: string;
      sourceUrl: string;
      tags: string[];
      novelty: number;
      embeddingLiteral: string;
    }> = [];

    for (const candidate of candidates) {
      // Stage 2: Distill candidate to compact IdeaAtom
      const distilled = distillDeterministically(candidate);
      if (!VALID_CATEGORIES.has(distilled.category)) {
        await supabase
          .from("refinery_candidates")
          .update({
            status: "rejected",
            rejection_reason: "invalid_category",
            processed_at: new Date().toISOString(),
          })
          .eq("id", candidate.id);
        continue;
      }

      // Stage 3: Embed & pgvector cosine deduplication (>= 0.88 rejected)
      const embedding = await generateAtomEmbedding({
        label: distilled.label,
        summary: distilled.summary,
        category: distilled.category,
        tags: distilled.tags,
      });
      const embeddingLiteral = toPgVectorLiteral(embedding);

      const { data: similar } = await supabase.rpc("match_similar_atoms", {
        p_query_embedding: embeddingLiteral,
        p_match_threshold: 0.88,
        p_match_count: 1,
        p_exclude_ids: [],
      });

      if (Array.isArray(similar) && similar.length > 0) {
        dedupRejected++;
        await supabase
          .from("refinery_candidates")
          .update({
            status: "duplicate",
            rejection_reason: `pgvector_duplicate:${similar[0].id}`,
            embedding: embeddingLiteral,
            processed_at: new Date().toISOString(),
          })
          .eq("id", candidate.id);
        continue;
      }

      acceptedAtoms.push({
        candidateId: candidate.id,
        ...distilled,
        embeddingLiteral,
      });
    }

    // Stage 4: Emit & publish daily Delta Pack when >= 2 vetted atoms pass gate
    let emittedPackId: string | null = null;
    if (acceptedAtoms.length >= 2) {
      emittedPackId = packId;
      await supabase.from("packs").upsert({
        id: packId,
        name: `Daily Signal · ${today}`,
        description:
          "Freshly distilled cross-domain thoughts from the Living World refinery.",
        version: `1.0.${today}`,
        schema_version: 2,
        kind: "daily",
        target_base_pack_id: "pack_core_v2",
        is_published: true,
        is_default: false,
        etag: `W/"daily-${today}-${acceptedAtoms.length}"`,
        published_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      });

      for (const atom of acceptedAtoms) {
        await supabase.from("atoms").upsert({
          id: atom.id,
          pack_id: packId,
          label: atom.label,
          summary: atom.summary,
          category: atom.category,
          rarity: atom.rarity,
          source_name: atom.sourceName,
          source_url: atom.sourceUrl,
          tags: atom.tags,
          novelty: atom.novelty,
          embedding: atom.embeddingLiteral,
          is_published: true,
        });
        await supabase
          .from("refinery_candidates")
          .update({
            status: "published",
            distilled_atom: atom,
            embedding: atom.embeddingLiteral,
            processed_at: new Date().toISOString(),
          })
          .eq("id", atom.candidateId);
      }

      // Connect each accepted daily atom into a cohesive traversable ring
      for (let i = 0; i < acceptedAtoms.length; i++) {
        const current = acceptedAtoms[i];
        const next = acceptedAtoms[(i + 1) % acceptedAtoms.length];
        if (current.id === next.id) continue;
        const { error: edgeErr } = await supabase.from("atom_edges").insert({
          pack_id: packId,
          source_atom_id: current.id,
          target_atom_id: next.id,
          type: "enables",
          directionality: "bidirectional",
          weight: 0.78,
        });
        if (edgeErr && edgeErr.code !== "23505") {
          throw edgeErr;
        }
      }
    }

    await supabase
      .from("refinery_runs")
      .update({
        status: "completed",
        ingested_count: candidates.length,
        dedup_rejected_count: dedupRejected,
        published_atom_count: acceptedAtoms.length,
        emitted_pack_id: emittedPackId,
        completed_at: new Date().toISOString(),
      })
      .eq("id", runRow.id);

    return new Response(
      JSON.stringify({
        runKey,
        status: "completed",
        ingested: candidates.length,
        dedupRejected,
        publishedAtoms: acceptedAtoms.length,
        emittedPackId,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (error) {
    await supabase
      .from("refinery_runs")
      .update({
        status: "failed",
        notes: error instanceof Error ? error.message : String(error),
        completed_at: new Date().toISOString(),
      })
      .eq("id", runRow.id);
    return jsonError(
      500,
      error instanceof Error ? error.message : "Refinery run failed.",
    );
  }
});

function distillDeterministically(candidate: CandidateRow) {
  const words = candidate.raw_title
    .replace(/[^a-zA-Z0-9\s-]/g, " ")
    .trim()
    .split(/\s+/)
    .slice(0, 3);
  const label = words.join(" ") || "Fresh Signal";
  const slug = `daily_${label.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "")}`;
  const summary =
    candidate.raw_excerpt.trim().slice(0, 140) ||
    `Distilled cultural signal exploring ${label.toLowerCase()}.`;

  return {
    id: slug,
    label,
    summary,
    category: "concept",
    rarity: "rare",
    sourceName: candidate.source_channel,
    sourceUrl: candidate.source_url,
    tags: ["daily_drop", candidate.source_channel.toLowerCase().replace(/\s+/g, "_")],
    novelty: 0.72,
  };
}
