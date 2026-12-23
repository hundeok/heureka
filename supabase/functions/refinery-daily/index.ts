import {
  generateAtomEmbeddingsBatch,
  toPgVectorLiteral,
} from "../_shared/embedding.ts";
import { generateGeminiJson } from "../_shared/gemini.ts";
import { corsHeaders, jsonError } from "../_shared/http.ts";
import { createServiceClient } from "../_shared/supabase.ts";

interface CandidateRow {
  id: number;
  source_channel: string;
  raw_title: string;
  raw_excerpt: string;
  source_url: string;
}

interface RawFeedItem {
  source_channel: string;
  raw_title: string;
  raw_excerpt: string;
  source_url: string;
}

interface DistilledAtom {
  candidateId: number;
  id: string;
  label: string;
  labelKo: string | null;
  summary: string;
  summaryKo: string | null;
  category: string;
  rarity: string;
  sourceName: string;
  sourceUrl: string;
  tags: string[];
  novelty: number;
}

interface DistilledDiscovery {
  atomAIndex: number;
  atomBIndex: number;
  title: string;
  titleKo: string | null;
  pitch: string;
  pitchKo: string | null;
  whyItWorks: string;
  whyItWorksKo: string | null;
  tags: string[];
  possibleForms: string[];
  possibleFormsKo: string[];
  noveltyScore: number;
  feasibilityScore: number;
}

interface GeminiBatchPayload {
  atoms?: Array<{
    candidateIndex?: number;
    label?: string;
    labelKo?: string;
    summary?: string;
    summaryKo?: string;
    category?: string;
    rarity?: string;
    tags?: string[];
    novelty?: number;
    sourceName?: string;
  }>;
  discoveries?: Array<{
    atomAIndex?: number;
    atomBIndex?: number;
    title?: string;
    titleKo?: string;
    pitch?: string;
    pitchKo?: string;
    whyItWorks?: string;
    whyItWorksKo?: string;
    tags?: string[];
    possibleForms?: string[];
    possibleFormsKo?: string[];
    noveltyScore?: number;
    feasibilityScore?: number;
  }>;
}

interface HousekeepingStats {
  staleRunsClosed: number;
  dailyPacksUnpublished: number;
  dailyEventsDeactivated: number;
  candidatesPruned: number;
  runsPruned: number;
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

const VALID_RARITIES = new Set(["common", "rare", "legendary"]);

const RETENTION_DAILY_PACK_DAYS = 7;
const RETENTION_DAILY_EVENT_DAYS = 3;
const RETENTION_CANDIDATE_DAYS = 30;
const RETENTION_RUN_LOG_DAYS = 90;

/**
 * 4-Stage Automated Atom Refinery (Zero-Maintenance Living World Pipeline):
 *   Stage 0: Auto-ingest fresh zero-auth public cultural/science/tech signals
 *            (Hacker News, Wikipedia Featured, arXiv) when queue < 8
 *   Stage 1: Fetch queued candidates from `public.refinery_candidates`
 *   Stage 2: Single-call Gemini batch distillation (`gemini-3.5-flash-lite`)
 *            into timeless 1–3 word Idea Atoms + curated cross-atom Discoveries
 *            (falls back deterministically if API is unavailable)
 *   Stage 3: Single-call `gemini-embedding-001:batchEmbedContents` (768-d) +
 *            existing-slug protection + pgvector cosine dedup (>= 0.88)
 *            => Total Gemini API calls per day: 2!
 *   Stage 4: Strictly verified publish of `pack_daily_YYYYMMDD` + active
 *            `dailyDrop` World Event + internal ring + semantic bridges into
 *            `pack_core_v2` + automated retention housekeeping (7d/30d/90d)
 */
Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonError(405, "Method not allowed. Use POST.");
  }

  const expectedSecret = Deno.env.get("REFINERY_CRON_SECRET")?.trim();
  const providedSecret = req.headers.get("x-refinery-secret")?.trim() ?? "";
  if (!expectedSecret) {
    return jsonError(503, "Refinery secret is not configured.");
  }
  if (!timingSafeEqual(providedSecret, expectedSecret)) {
    return jsonError(401, "Unauthorized refinery trigger.");
  }

  const supabase = createServiceClient();

  // Optional secret-gated maintenance action: backfill Korean editorial copy
  // for existing published daily packs (`pack_daily_*`) in a single Gemini call.
  let bodyAction: string | null = null;
  let bodyPackId: string | null = null;
  try {
    const rawBody = await req.text();
    if (rawBody.trim().startsWith("{")) {
      const parsed = JSON.parse(rawBody) as {
        action?: unknown;
        packId?: unknown;
      };
      if (typeof parsed.action === "string") {
        bodyAction = parsed.action.trim();
      }
      if (typeof parsed.packId === "string" && parsed.packId.trim().length > 0) {
        bodyPackId = parsed.packId.trim();
      }
    }
  } catch {
    // Empty or non-JSON body is normal for scheduled daily cron triggers.
  }

  if (bodyAction === "backfill_ko") {
    try {
      const result = await backfillDailyKoreanCopy(supabase, bodyPackId);
      return new Response(JSON.stringify(result), {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    } catch (error) {
      return jsonError(
        500,
        error instanceof Error ? error.message : "Korean backfill failed.",
      );
    }
  }

  const now = new Date();
  const utcIsoDate = now.toISOString().slice(0, 10);
  // Align pack/event calendar naming to KST (UTC+9) so the 06:00 KST daily run
  // stamps today's local date instead of yesterday's UTC date.
  const isoDate = new Date(now.getTime() + 9 * 60 * 60 * 1000)
    .toISOString()
    .slice(0, 10);
  const today = isoDate.replace(/-/g, "");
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
    // Stage 0: Check existing queue & auto-ingest public signals if needed
    const { count: initialQueuedCount, error: countErr } = await supabase
      .from("refinery_candidates")
      .select("id", { count: "exact", head: true })
      .eq("status", "queued");
    if (countErr) throw new Error(`queue_count: ${countErr.message}`);

    let autoIngested = 0;
    if ((initialQueuedCount ?? 0) < 8) {
      autoIngested = await autoIngestPublicSignals(supabase, utcIsoDate);
    }

    // Stage 1: Fetch up to 10 queued raw candidates
    const { data: queued, error: queueErr } = await supabase
      .from("refinery_candidates")
      .select("id, source_channel, raw_title, raw_excerpt, source_url")
      .eq("status", "queued")
      .order("created_at", { ascending: true })
      .limit(10);
    if (queueErr) throw new Error(`queue_fetch: ${queueErr.message}`);

    const candidates = (queued ?? []) as CandidateRow[];
    if (candidates.length === 0) {
      const housekeeping = await runRetentionHousekeeping(supabase, now, runRow.id);
      await assertOk(
        "run_complete_empty",
        supabase
          .from("refinery_runs")
          .update({
            status: "completed",
            notes: `empty_queue; autoIngested=${autoIngested}; housekeeping=${JSON.stringify(housekeeping)}`,
            completed_at: new Date().toISOString(),
          })
          .eq("id", runRow.id),
      );
      return new Response(
        JSON.stringify({
          runKey,
          status: "completed",
          autoIngested,
          publishedAtoms: 0,
          housekeeping,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // Stage 2: Batch distill all queued candidates in ONE Gemini call
    const batchResult = await distillBatchWithGemini(candidates);
    const modelUsed = batchResult.modelUsed;
    const usedGemini = modelUsed !== "deterministic-fallback";

    const validEntries: Array<{
      candidateIndex: number;
      candidate: CandidateRow;
      distilled: DistilledAtom;
    }> = [];

    for (let i = 0; i < candidates.length; i++) {
      const candidate = candidates[i];
      const fromGemini = batchResult.atomsByIndex.get(i);

      // When Gemini succeeded but intentionally omitted a noisy/political item,
      // reject it cleanly instead of leaking raw headline fallback text.
      if (usedGemini && !fromGemini) {
        await assertOk(
          "candidate_reject_gemini_omitted",
          supabase
            .from("refinery_candidates")
            .update({
              status: "rejected",
              rejection_reason: "gemini_omitted",
              processed_at: now.toISOString(),
            })
            .eq("id", candidate.id),
        );
        continue;
      }

      const distilled = fromGemini ?? distillDeterministically(candidate);

      if (
        !VALID_CATEGORIES.has(distilled.category) ||
        !distilled.id ||
        hasNoisyUrlOrHtml(distilled.label) ||
        hasNoisyUrlOrHtml(distilled.summary)
      ) {
        await assertOk(
          "candidate_reject_invalid",
          supabase
            .from("refinery_candidates")
            .update({
              status: "rejected",
              rejection_reason:
                hasNoisyUrlOrHtml(distilled.label) ||
                hasNoisyUrlOrHtml(distilled.summary)
                  ? "noisy_raw_text"
                  : "invalid_category",
              processed_at: now.toISOString(),
            })
            .eq("id", candidate.id),
        );
        continue;
      }

      validEntries.push({ candidateIndex: i, candidate, distilled });
    }

    // Stage 3A: ONE single Gemini batchEmbedContents call for all valid atoms
    const batchEmbeddings = await generateAtomEmbeddingsBatch(
      validEntries.map((entry) => ({
        label: entry.distilled.label,
        summary: entry.distilled.summary,
        category: entry.distilled.category,
        tags: entry.distilled.tags,
      })),
    );
    const embeddingMode = batchEmbeddings.mode;

    // Pre-check existing atom IDs in DB so a daily run NEVER overwrites an atom
    // owned by another pack (core, theme, event, or an earlier daily pack).
    const packId = `pack_daily_${today}`;
    const candidateSlugs = Array.from(
      new Set(validEntries.map((e) => e.distilled.id)),
    );
    const { data: existingAtomRows, error: existingAtomsErr } =
      candidateSlugs.length > 0
        ? await supabase
            .from("atoms")
            .select("id, pack_id")
            .in("id", candidateSlugs)
        : { data: [], error: null };
    if (existingAtomsErr) {
      throw new Error(`existing_atoms_check: ${existingAtomsErr.message}`);
    }
    const existingOwnerBySlug = new Map<string, string>(
      (existingAtomRows ?? []).map((row) => [String(row.id), String(row.pack_id)]),
    );

    let dedupRejected = 0;
    const acceptedAtoms: Array<
      DistilledAtom & {
        candidateIndex: number;
        embeddingLiteral: string;
        bridgeTargetId: string | null;
      }
    > = [];
    const seenSlugs = new Set<string>();

    // Stage 3B: Existing-slug protection + pgvector cosine dedup (>= 0.88)
    for (let idx = 0; idx < validEntries.length; idx++) {
      const { candidateIndex, candidate, distilled } = validEntries[idx];
      const embeddingLiteral = toPgVectorLiteral(batchEmbeddings.vectors[idx]);

      if (seenSlugs.has(distilled.id)) {
        dedupRejected++;
        await assertOk(
          "candidate_batch_dup",
          supabase
            .from("refinery_candidates")
            .update({
              status: "duplicate",
              rejection_reason: `batch_duplicate:${distilled.id}`,
              embedding: embeddingLiteral,
              processed_at: now.toISOString(),
            })
            .eq("id", candidate.id),
        );
        continue;
      }

      const existingOwner = existingOwnerBySlug.get(distilled.id);
      if (existingOwner && existingOwner !== packId) {
        dedupRejected++;
        await assertOk(
          "candidate_slug_dup",
          supabase
            .from("refinery_candidates")
            .update({
              status: "duplicate",
              rejection_reason: `slug_owned_by:${existingOwner}`,
              embedding: embeddingLiteral,
              processed_at: now.toISOString(),
            })
            .eq("id", candidate.id),
        );
        continue;
      }

      const { data: similar, error: simErr } = await supabase.rpc(
        "match_similar_atoms",
        {
          p_query_embedding: embeddingLiteral,
          p_match_threshold: 0.88,
          p_match_count: 1,
          p_exclude_ids: [distilled.id],
        },
      );
      if (simErr) throw new Error(`pgvector_dedup: ${simErr.message}`);

      if (Array.isArray(similar) && similar.length > 0) {
        dedupRejected++;
        await assertOk(
          "candidate_pgvector_dup",
          supabase
            .from("refinery_candidates")
            .update({
              status: "duplicate",
              rejection_reason: `pgvector_duplicate:${similar[0].id}`,
              embedding: embeddingLiteral,
              processed_at: now.toISOString(),
            })
            .eq("id", candidate.id),
        );
        continue;
      }

      // Find closest existing semantic cousin (0.40..0.87) for cross-pack bridge
      const { data: cousins, error: cousinErr } = await supabase.rpc(
        "match_similar_atoms",
        {
          p_query_embedding: embeddingLiteral,
          p_match_threshold: 0.40,
          p_match_count: 1,
          p_exclude_ids: [distilled.id],
        },
      );
      const bridgeTargetId =
        !cousinErr && Array.isArray(cousins) && cousins.length > 0
          ? String(cousins[0].id)
          : null;

      seenSlugs.add(distilled.id);
      acceptedAtoms.push({
        ...distilled,
        candidateIndex,
        embeddingLiteral,
        bridgeTargetId,
      });
    }

    // Stage 4: Strictly verified publish of Daily Delta Pack + Daily Drop Event
    let emittedPackId: string | null = null;
    let emittedEventId: string | null = null;
    let publishedDiscoveries = 0;

    if (acceptedAtoms.length >= 2) {
      emittedPackId = packId;
      emittedEventId = `event_daily_${today}`;
      const etag = `W/"daily-${today}-${acceptedAtoms.length}-${now.getTime().toString(36)}"`;

      await assertOk(
        "upsert_daily_pack",
        supabase.from("packs").upsert({
          id: packId,
          name: `Daily Signal · ${isoDate}`,
          description:
            "Freshly distilled cross-domain ideas from today's science, culture, and invention currents.",
          version: `1.0.${today}`,
          schema_version: 2,
          kind: "daily",
          target_base_pack_id: "pack_core_v2",
          is_published: true,
          is_default: false,
          etag,
          published_at: now.toISOString(),
          updated_at: now.toISOString(),
        }),
      );

      for (const atom of acceptedAtoms) {
        await assertOk(
          `upsert_atom:${atom.id}`,
          supabase.from("atoms").upsert({
            id: atom.id,
            pack_id: packId,
            label: atom.label,
            label_ko: atom.labelKo,
            summary: atom.summary,
            summary_ko: atom.summaryKo,
            category: atom.category,
            rarity: atom.rarity,
            source_name: atom.sourceName,
            source_url: atom.sourceUrl,
            tags: atom.tags,
            novelty: atom.novelty,
            embedding: atom.embeddingLiteral,
            is_published: true,
          }),
        );
        await assertOk(
          `mark_candidate_published:${atom.candidateId}`,
          supabase
            .from("refinery_candidates")
            .update({
              status: "published",
              distilled_atom: {
                id: atom.id,
                label: atom.label,
                summary: atom.summary,
                category: atom.category,
                rarity: atom.rarity,
                tags: atom.tags,
                novelty: atom.novelty,
                modelUsed,
                embeddingMode,
              },
              embedding: atom.embeddingLiteral,
              processed_at: now.toISOString(),
            })
            .eq("id", atom.candidateId),
        );
      }

      // Connect accepted daily atoms in a traversable ring + cross-pack bridges
      for (let i = 0; i < acceptedAtoms.length; i++) {
        const current = acceptedAtoms[i];
        const next = acceptedAtoms[(i + 1) % acceptedAtoms.length];
        if (current.id !== next.id) {
          const { error: edgeErr } = await supabase.from("atom_edges").insert({
            pack_id: packId,
            source_atom_id: current.id,
            target_atom_id: next.id,
            type: i % 2 === 0 ? "enables" : "amplifies",
            directionality: "bidirectional",
            weight: 0.78,
          });
          if (edgeErr && edgeErr.code !== "23505") {
            throw new Error(`insert_ring_edge: ${edgeErr.message}`);
          }
        }

        if (current.bridgeTargetId && current.bridgeTargetId !== current.id) {
          const { error: bridgeErr } = await supabase.from("atom_edges").insert({
            pack_id: packId,
            source_atom_id: current.id,
            target_atom_id: current.bridgeTargetId,
            type: "resembles",
            directionality: "bidirectional",
            weight: 0.74,
          });
          if (bridgeErr && bridgeErr.code !== "23505" && bridgeErr.code !== "23503") {
            throw new Error(`insert_bridge_edge: ${bridgeErr.message}`);
          }
        }
      }

      // Publish Gemini-curated cross-atom discoveries (deduped by canonical pair)
      const acceptedByCandidateIdx = new Map(
        acceptedAtoms.map((a) => [a.candidateIndex, a]),
      );
      const seenDiscoveryPairs = new Set<string>();
      for (let dIdx = 0; dIdx < batchResult.discoveries.length; dIdx++) {
        const disc = batchResult.discoveries[dIdx];
        const atomA = acceptedByCandidateIdx.get(disc.atomAIndex);
        const atomB = acceptedByCandidateIdx.get(disc.atomBIndex);
        if (!atomA || !atomB || atomA.id === atomB.id) continue;

        const [firstId, secondId] =
          atomA.id.localeCompare(atomB.id) < 0
            ? [atomA.id, atomB.id]
            : [atomB.id, atomA.id];
        const pairKey = `${firstId}::${secondId}`;
        if (seenDiscoveryPairs.has(pairKey)) continue;
        seenDiscoveryPairs.add(pairKey);

        const discoveryId = `disc_${today}_${dIdx + 1}_${firstId.slice(0, 12)}`;
        const { error: discErr } = await supabase.from("discoveries").upsert({
          id: discoveryId,
          pack_id: packId,
          atom_a_id: firstId,
          atom_b_id: secondId,
          title: disc.title,
          title_ko: disc.titleKo,
          pitch: disc.pitch,
          pitch_ko: disc.pitchKo,
          why_it_works: disc.whyItWorks,
          why_it_works_ko: disc.whyItWorksKo,
          tags: disc.tags,
          possible_forms: disc.possibleForms,
          possible_forms_ko: disc.possibleFormsKo,
          novelty_score: disc.noveltyScore,
          feasibility_score: disc.feasibilityScore,
          origin_type: "curated",
          mutations: [],
        });
        if (discErr && discErr.code !== "23505") {
          throw new Error(`upsert_discovery: ${discErr.message}`);
        }
        if (!discErr) publishedDiscoveries++;
      }

      // Surface today's Daily Drop as an active World Event
      const expiresAt = new Date(now.getTime() + RETENTION_DAILY_PACK_DAYS * 86_400_000);
      await assertOk(
        "upsert_daily_event",
        supabase.from("world_events").upsert({
          id: emittedEventId,
          title: `Daily Signal · ${isoDate}`,
          subtitle: `${acceptedAtoms.length} freshly distilled ideas from science, design, and culture.`,
          pack_id: packId,
          kind: "dailyDrop",
          starts_at: now.toISOString(),
          ends_at: expiresAt.toISOString(),
          is_active: true,
        }),
      );
    } else if (acceptedAtoms.length === 1) {
      // Single surviving atom is returned to queue? Mark rejected_insufficient_batch
      // only if nothing can pair; keeping it queued would cause infinite re-processing.
      const solo = acceptedAtoms[0];
      await assertOk(
        "candidate_insufficient_batch",
        supabase
          .from("refinery_candidates")
          .update({
            status: "rejected",
            rejection_reason: "insufficient_batch_size",
            embedding: solo.embeddingLiteral,
            processed_at: now.toISOString(),
          })
          .eq("id", solo.candidateId),
      );
    }

    // Stage 5: Automated 10-year DB & Manifest retention housekeeping
    const housekeeping = await runRetentionHousekeeping(supabase, now, runRow.id);

    await assertOk(
      "complete_refinery_run",
      supabase
        .from("refinery_runs")
        .update({
          status: "completed",
          ingested_count: candidates.length,
          dedup_rejected_count: dedupRejected,
          published_atom_count: emittedPackId ? acceptedAtoms.length : 0,
          emitted_pack_id: emittedPackId,
          notes: `model=${modelUsed}; embed=${embeddingMode}; autoIngested=${autoIngested}; discoveries=${publishedDiscoveries}; housekeeping=${JSON.stringify(housekeeping)}`,
          completed_at: new Date().toISOString(),
        })
        .eq("id", runRow.id),
    );

    return new Response(
      JSON.stringify({
        runKey,
        status: "completed",
        modelUsed,
        embeddingMode,
        autoIngested,
        ingested: candidates.length,
        dedupRejected,
        publishedAtoms: emittedPackId ? acceptedAtoms.length : 0,
        publishedDiscoveries,
        emittedPackId,
        emittedEventId,
        housekeeping,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    await supabase
      .from("refinery_runs")
      .update({
        status: "failed",
        notes: message.slice(0, 500),
        completed_at: new Date().toISOString(),
      })
      .eq("id", runRow.id);
    return jsonError(500, message || "Refinery run failed.");
  }
});

// ─────────────────────────────────────────────────────────────────────────────
// Stage 5: Automated Retention & DB Hygiene (Keeps Manifest & 500MB DB Bounded)
// ─────────────────────────────────────────────────────────────────────────────

async function runRetentionHousekeeping(
  supabase: ReturnType<typeof createServiceClient>,
  now: Date,
  currentRunId: number,
): Promise<HousekeepingStats> {
  const stats: HousekeepingStats = {
    staleRunsClosed: 0,
    dailyPacksUnpublished: 0,
    dailyEventsDeactivated: 0,
    candidatesPruned: 0,
    runsPruned: 0,
  };

  try {
    // 1. Close any abandoned `running` runs older than 1 hour
    const staleRunCutoff = new Date(now.getTime() - 60 * 60 * 1000).toISOString();
    const { data: closedRuns } = await supabase
      .from("refinery_runs")
      .update({
        status: "failed",
        notes: "stale_run_timeout",
        completed_at: now.toISOString(),
      })
      .eq("status", "running")
      .neq("id", currentRunId)
      .lt("started_at", staleRunCutoff)
      .select("id");
    stats.staleRunsClosed = closedRuns?.length ?? 0;

    // 2. Unpublish daily packs older than 7 days so `v1-manifest` stays lean forever
    const packCutoff = new Date(
      now.getTime() - RETENTION_DAILY_PACK_DAYS * 86_400_000,
    ).toISOString();
    const { data: unpublishedPacks } = await supabase
      .from("packs")
      .update({ is_published: false, updated_at: now.toISOString() })
      .eq("kind", "daily")
      .eq("is_published", true)
      .lt("published_at", packCutoff)
      .select("id");
    stats.dailyPacksUnpublished = unpublishedPacks?.length ?? 0;

    // 3. Deactivate dailyDrop events older than 3 days
    const eventCutoff = new Date(
      now.getTime() - RETENTION_DAILY_EVENT_DAYS * 86_400_000,
    ).toISOString();
    const { data: deactivatedEvents } = await supabase
      .from("world_events")
      .update({ is_active: false })
      .eq("kind", "dailyDrop")
      .eq("is_active", true)
      .lt("starts_at", eventCutoff)
      .select("id");
    stats.dailyEventsDeactivated = deactivatedEvents?.length ?? 0;

    // 4. Prune processed candidate staging rows older than 30 days
    const candidateCutoff = new Date(
      now.getTime() - RETENTION_CANDIDATE_DAYS * 86_400_000,
    ).toISOString();
    const { data: prunedCandidates } = await supabase
      .from("refinery_candidates")
      .delete()
      .in("status", ["published", "duplicate", "rejected"])
      .lt("processed_at", candidateCutoff)
      .select("id");
    stats.candidatesPruned = prunedCandidates?.length ?? 0;

    // 5. Prune historical run audit logs older than 90 days
    const runCutoff = new Date(
      now.getTime() - RETENTION_RUN_LOG_DAYS * 86_400_000,
    ).toISOString();
    const { data: prunedRuns } = await supabase
      .from("refinery_runs")
      .delete()
      .neq("id", currentRunId)
      .lt("started_at", runCutoff)
      .select("id");
    stats.runsPruned = prunedRuns?.length ?? 0;
  } catch {
    // Housekeeping is strictly best-effort and must never fail a published daily pack.
  }

  return stats;
}

async function assertOk(
  context: string,
  operation: PromiseLike<{ error: { message: string } | null }>,
): Promise<void> {
  const { error } = await operation;
  if (error) {
    throw new Error(`${context}: ${error.message}`);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stage 0: Zero-Auth Public Signal Harvesters (HN + Wikipedia + arXiv)
// ─────────────────────────────────────────────────────────────────────────────

async function autoIngestPublicSignals(
  supabase: ReturnType<typeof createServiceClient>,
  isoDate: string,
): Promise<number> {
  const [hnItems, wikiItems, arxivItems] = await Promise.all([
    fetchHackerNewsSignals(4),
    fetchWikipediaSignals(isoDate, 4),
    fetchArxivSignals(4),
  ]);

  const combined: RawFeedItem[] = [...hnItems, ...wikiItems, ...arxivItems];
  if (combined.length === 0) return 0;

  const { data: recentRows } = await supabase
    .from("refinery_candidates")
    .select("source_url, raw_title")
    .order("created_at", { ascending: false })
    .limit(200);

  const seenUrls = new Set<string>();
  const seenTitles = new Set<string>();
  for (const row of recentRows ?? []) {
    if (row.source_url) seenUrls.add(String(row.source_url));
    if (row.raw_title) seenTitles.add(String(row.raw_title).toLowerCase());
  }

  const freshRows: RawFeedItem[] = [];
  for (const item of combined) {
    const titleKey = item.raw_title.trim().toLowerCase();
    if (!titleKey || seenTitles.has(titleKey)) continue;
    if (item.source_url && seenUrls.has(item.source_url)) continue;
    seenTitles.add(titleKey);
    if (item.source_url) seenUrls.add(item.source_url);
    freshRows.push(item);
  }

  if (freshRows.length === 0) return 0;

  const { error } = await supabase.from("refinery_candidates").insert(
    freshRows.map((item) => ({
      source_channel: item.source_channel,
      raw_title: item.raw_title,
      raw_excerpt: item.raw_excerpt,
      source_url: item.source_url,
      status: "queued",
    })),
  );
  if (error) return 0;
  return freshRows.length;
}

async function fetchWithTimeout(
  url: string,
  timeoutMs = 8_000,
  headers?: HeadersInit,
): Promise<Response | null> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(url, {
      headers: {
        "User-Agent": "HEUREKA-Living-Refinery/1.0 (+https://github.com/hundeok/heureka)",
        ...headers,
      },
      signal: controller.signal,
    });
    return res.ok ? res : null;
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

async function fetchHackerNewsSignals(limit: number): Promise<RawFeedItem[]> {
  const topRes = await fetchWithTimeout(
    "https://hacker-news.firebaseio.com/v0/topstories.json",
  );
  if (!topRes) return [];
  const ids = (await topRes.json()) as number[];
  if (!Array.isArray(ids)) return [];

  const sampleIds = ids.slice(0, limit * 2);
  const stories = await Promise.all(
    sampleIds.map(async (id) => {
      const res = await fetchWithTimeout(
        `https://hacker-news.firebaseio.com/v0/item/${id}.json`,
        5_000,
      );
      if (!res) return null;
      return (await res.json()) as {
        title?: string;
        url?: string;
        text?: string;
        type?: string;
      };
    }),
  );

  const items: RawFeedItem[] = [];
  for (const s of stories) {
    if (!s || s.type !== "story" || !s.title) continue;
    const title = s.title.trim();
    if (title.length < 12) continue;
    items.push({
      source_channel: "Hacker News",
      raw_title: title.slice(0, 180),
      raw_excerpt: stripHtml(s.text ?? title).slice(0, 320),
      source_url: s.url ?? "",
    });
    if (items.length >= limit) break;
  }
  return items;
}

async function fetchWikipediaSignals(
  isoDate: string,
  limit: number,
): Promise<RawFeedItem[]> {
  const [yyyy, mm, dd] = isoDate.split("-");
  const res = await fetchWithTimeout(
    `https://en.wikipedia.org/api/rest_v1/feed/featured/${yyyy}/${mm}/${dd}`,
  );
  if (!res) return [];
  const data = (await res.json()) as {
    tfa?: {
      titles?: { normalized?: string };
      extract?: string;
      content_urls?: { desktop?: { page?: string } };
    };
    mostread?: {
      articles?: Array<{
        titles?: { normalized?: string };
        description?: string;
        extract?: string;
        content_urls?: { desktop?: { page?: string } };
      }>;
    };
  };

  const items: RawFeedItem[] = [];
  if (data.tfa?.titles?.normalized && data.tfa.extract) {
    items.push({
      source_channel: "Wikipedia Featured",
      raw_title: data.tfa.titles.normalized.slice(0, 180),
      raw_excerpt: data.tfa.extract.slice(0, 320),
      source_url: data.tfa.content_urls?.desktop?.page ?? "",
    });
  }

  for (const art of data.mostread?.articles ?? []) {
    const title = art.titles?.normalized?.trim() ?? "";
    const excerpt = (art.extract ?? art.description ?? "").trim();
    if (!title || !excerpt || title.includes(":") || title.startsWith("Main Page")) {
      continue;
    }
    items.push({
      source_channel: "Wikipedia Culture",
      raw_title: title.slice(0, 180),
      raw_excerpt: excerpt.slice(0, 320),
      source_url: art.content_urls?.desktop?.page ?? "",
    });
    if (items.length >= limit) break;
  }
  return items;
}

async function fetchArxivSignals(limit: number): Promise<RawFeedItem[]> {
  const res = await fetchWithTimeout(
    `https://export.arxiv.org/api/query?search_query=cat:cs.HC+OR+cat:cs.AI+OR+cat:physics.pop-ph&sortBy=submittedDate&sortOrder=descending&max_results=${limit + 2}`,
    10_000,
  );
  if (!res) return [];
  const xml = await res.text();
  const entries = xml.split("<entry>").slice(1);
  const items: RawFeedItem[] = [];

  for (const entry of entries) {
    const titleMatch = entry.match(/<title>([\s\S]*?)<\/title>/i);
    const summaryMatch = entry.match(/<summary>([\s\S]*?)<\/summary>/i);
    const idMatch = entry.match(/<id>([\s\S]*?)<\/id>/i);
    if (!titleMatch || !summaryMatch) continue;

    const title = titleMatch[1].replace(/\s+/g, " ").trim();
    const excerpt = summaryMatch[1].replace(/\s+/g, " ").trim();
    const url = idMatch ? idMatch[1].trim() : "";
    if (!title || !excerpt) continue;

    items.push({
      source_channel: "arXiv Frontier",
      raw_title: title.slice(0, 180),
      raw_excerpt: excerpt.slice(0, 320),
      source_url: url,
    });
    if (items.length >= limit) break;
  }
  return items;
}

function stripHtml(text: string): string {
  return text.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim();
}

// ─────────────────────────────────────────────────────────────────────────────
// Stage 2: Single-Call Gemini Batch Distillation (1 API call / day!)
// ─────────────────────────────────────────────────────────────────────────────

async function distillBatchWithGemini(candidates: CandidateRow[]): Promise<{
  modelUsed: string;
  atomsByIndex: Map<number, DistilledAtom>;
  discoveries: DistilledDiscovery[];
}> {
  const atomsByIndex = new Map<number, DistilledAtom>();
  const discoveries: DistilledDiscovery[] = [];

  const numberedInputs = candidates
    .map(
      (c, i) =>
        `[${i}] (${c.source_channel}) ${c.raw_title} — ${c.raw_excerpt.slice(0, 220)}`,
    )
    .join("\n");

  const prompt = [
    `You are the bilingual (English + Korean) editorial distiller for HEUREKA, a serene sky-themed creativity game where players collide poetic 1-to-3-word Idea Atoms to spark original inventions, films, products, and artifacts.`,
    `Distill EVERY numbered raw cultural/scientific signal below into a timeless, concrete, evocative 1-to-3-word English Idea Atom AND a natural, poetic 1-to-3-word Korean equivalent (labelKo, summaryKo). Strip away breaking-news phrasing, dates, company names, and celebrity names—extract the underlying enduring concept, mechanism, desire, visual motif, or tension.`,
    `Korean style rules: natural native Korean (never awkward literal translation), concise cloud label (2–10 Korean characters, max 3 words), calm editorial sentence for summaryKo (<=110 chars).`,
    `Then invent 3 surprising cross-domain Discoveries by colliding pairs of these distilled atoms (use their candidateIndex values), with BOTH English and natural Korean editorial copy.`,
    `Valid categories ONLY: concept, desire, problem, mechanism, technology, worldview, emotion, visualMotif, medium, businessModel, constraint.`,
    `Valid rarities ONLY: common, rare, legendary (use legendary at most once).`,
    `Return STRICT JSON object with this exact shape:`,
    `{"atoms":[{"candidateIndex":0,"label":"1-3 Word Title Case","labelKo":"자연스러운 한국어 구름 이름","summary":"One crisp evocative sentence (<=130 chars).","summaryKo":"감각적이고 간결한 한국어 한 문장.","category":"mechanism","rarity":"rare","sourceName":"Domain or Field","tags":["tag_one","tag_two"],"novelty":0.74}],"discoveries":[{"atomAIndex":0,"atomBIndex":1,"title":"Memorable Concept Name","titleKo":"기억에 남는 한국어 컨셉명","pitch":"One vivid sentence describing the invention or artifact.","pitchKo":"발명품이나 작품을 생생하게 그린 한국어 한 문장.","whyItWorks":"One sharp sentence explaining why the collision sparks magic.","whyItWorksKo":"이 조합이 매력적인 이유를 짚는 한국어 한 문장.","tags":["tag1","tag2"],"possibleForms":["Mobile App","Interactive Installation"],"possibleFormsKo":["모바일 앱","인터랙티브 설치"],"noveltyScore":0.82,"feasibilityScore":0.76}]}`,
    `\nRaw signals:\n${numberedInputs}`,
  ].join("\n");

  const result = await generateGeminiJson<GeminiBatchPayload>({
    prompt,
    temperature: 0.7,
    timeoutMs: 28_000,
    ignoreEnvModel: true,
    models: ["gemini-3-flash-preview", "gemini-3.5-flash-lite", "gemini-3.5-flash"],
  });

  if (!result) {
    return { modelUsed: "deterministic-fallback", atomsByIndex, discoveries };
  }

  for (const item of result.data.atoms ?? []) {
    const idx = Number(item.candidateIndex);
    if (!Number.isInteger(idx) || idx < 0 || idx >= candidates.length) continue;
    const candidate = candidates[idx];

    const label = String(item.label ?? "").trim().slice(0, 36);
    const labelKo = cleanOptionalText(item.labelKo, 28);
    const summary = String(item.summary ?? "").trim().slice(0, 150);
    const summaryKo = cleanOptionalText(item.summaryKo, 150);
    const category = String(item.category ?? "concept").trim();
    const rawRarity = String(item.rarity ?? "rare").trim();
    const rarity = VALID_RARITIES.has(rawRarity) ? rawRarity : "rare";
    if (!label || !summary || !VALID_CATEGORIES.has(category)) continue;

    const slug = `daily_${label.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "")}`;
    if (!slug || slug === "daily_") continue;

    const tags = Array.isArray(item.tags)
      ? item.tags
          .map((t) => String(t).trim().toLowerCase().replace(/\s+/g, "_"))
          .filter(Boolean)
          .slice(0, 4)
      : ["daily_signal"];
    if (!tags.includes("daily_drop")) tags.unshift("daily_drop");

    const novelty = Math.min(0.96, Math.max(0.35, Number(item.novelty ?? 0.74)));
    const sourceName =
      String(item.sourceName ?? candidate.source_channel).trim() ||
      candidate.source_channel;

    atomsByIndex.set(idx, {
      candidateId: candidate.id,
      id: slug,
      label,
      labelKo,
      summary,
      summaryKo,
      category,
      rarity,
      sourceName,
      sourceUrl: candidate.source_url,
      tags: tags.slice(0, 4),
      novelty,
    });
  }

  for (const disc of (result.data.discoveries ?? []).slice(0, 4)) {
    const aIdx = Number(disc.atomAIndex);
    const bIdx = Number(disc.atomBIndex);
    if (
      !Number.isInteger(aIdx) ||
      !Number.isInteger(bIdx) ||
      aIdx === bIdx ||
      !atomsByIndex.has(aIdx) ||
      !atomsByIndex.has(bIdx)
    ) {
      continue;
    }
    const title = String(disc.title ?? "").trim().slice(0, 72);
    const titleKo = cleanOptionalText(disc.titleKo, 64);
    const pitch = String(disc.pitch ?? "").trim().slice(0, 220);
    const pitchKo = cleanOptionalText(disc.pitchKo, 220);
    const whyItWorks = String(disc.whyItWorks ?? "").trim().slice(0, 220);
    const whyItWorksKo = cleanOptionalText(disc.whyItWorksKo, 220);
    if (!title || !pitch || !whyItWorks) continue;

    const tags = Array.isArray(disc.tags)
      ? disc.tags.map((t) => String(t).trim().toLowerCase()).filter(Boolean).slice(0, 4)
      : ["daily_drop"];
    const possibleForms = Array.isArray(disc.possibleForms)
      ? disc.possibleForms.map((f) => String(f).trim()).filter(Boolean).slice(0, 4)
      : ["Interactive Prototype", "Micro-App"];
    const possibleFormsKo = Array.isArray(disc.possibleFormsKo)
      ? disc.possibleFormsKo.map((f) => String(f).trim()).filter(Boolean).slice(0, 4)
      : [];

    discoveries.push({
      atomAIndex: aIdx,
      atomBIndex: bIdx,
      title,
      titleKo,
      pitch,
      pitchKo,
      whyItWorks,
      whyItWorksKo,
      tags,
      possibleForms,
      possibleFormsKo,
      noveltyScore: Math.min(0.98, Math.max(0.35, Number(disc.noveltyScore ?? 0.8))),
      feasibilityScore: Math.min(
        0.98,
        Math.max(0.35, Number(disc.feasibilityScore ?? 0.75)),
      ),
    });
  }

  return { modelUsed: result.model, atomsByIndex, discoveries };
}

function cleanOptionalText(value: unknown, maxLen: number): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim().slice(0, maxLen);
  return trimmed.length > 0 ? trimmed : null;
}

async function backfillDailyKoreanCopy(
  supabase: ReturnType<typeof createServiceClient>,
  targetPackId: string | null,
): Promise<{
  status: string;
  modelUsed: string;
  updatedAtoms: number;
  updatedDiscoveries: number;
  packsTouched: string[];
  remainingPacks: string[];
}> {
  let packQuery = supabase
    .from("packs")
    .select("id")
    .eq("kind", "daily")
    .eq("is_published", true)
    .order("published_at", { ascending: false });
  if (targetPackId) {
    packQuery = packQuery.eq("id", targetPackId);
  }
  const { data: dailyPacks, error: packsErr } = await packQuery;
  if (packsErr) throw new Error(`backfill_packs: ${packsErr.message}`);

  const allPackIds = (dailyPacks ?? []).map((p) => String(p.id));
  if (allPackIds.length === 0) {
    return {
      status: "noop",
      modelUsed: "none",
      updatedAtoms: 0,
      updatedDiscoveries: 0,
      packsTouched: [],
      remainingPacks: [],
    };
  }

  // Pick the newest published daily pack that still has missing Korean copy
  // so each Gemini call translates only 1 pack (~10 atoms + ~3 discoveries)
  // in ~6-10s with zero risk of function timeout.
  let chosenPackId: string | null = null;
  let missingAtoms: Array<{
    id: string;
    pack_id: string;
    label: string;
    summary: string;
    category: string;
  }> = [];
  let missingDiscoveries: Array<{
    id: string;
    pack_id: string;
    title: string;
    pitch: string;
    why_it_works: string;
    possible_forms: string[];
  }> = [];
  const remainingPacks: string[] = [];

  for (const pid of allPackIds) {
    const [aRes, dRes] = await Promise.all([
      supabase
        .from("atoms")
        .select("id, pack_id, label, summary, category")
        .eq("pack_id", pid)
        .is("label_ko", null),
      supabase
        .from("discoveries")
        .select("id, pack_id, title, pitch, why_it_works, possible_forms")
        .eq("pack_id", pid)
        .is("title_ko", null),
    ]);
    if (aRes.error) throw new Error(`backfill_atoms: ${aRes.error.message}`);
    if (dRes.error) {
      throw new Error(`backfill_discoveries: ${dRes.error.message}`);
    }
    const aRows = aRes.data ?? [];
    const dRows = dRes.data ?? [];
    if (aRows.length === 0 && dRows.length === 0) continue;
    if (!chosenPackId) {
      chosenPackId = pid;
      missingAtoms = aRows;
      missingDiscoveries = dRows;
    } else {
      remainingPacks.push(pid);
    }
  }

  if (!chosenPackId) {
    return {
      status: "already_complete",
      modelUsed: "none",
      updatedAtoms: 0,
      updatedDiscoveries: 0,
      packsTouched: [],
      remainingPacks: [],
    };
  }

  const prompt = [
    `You are the Korean editorial translator for HEUREKA, a serene sky-themed creativity game.`,
    `Translate EVERY atom and discovery below into natural, poetic, native Korean (never awkward literal translation).`,
    `Rules:`,
    `- Atom labelKo: crisp 1-to-3-word Korean cloud label (2-10 Korean chars, fits cleanly inside a floating cloud).`,
    `- Atom summaryKo: one calm, evocative Korean sentence (<=110 chars).`,
    `- Discovery titleKo: memorable Korean concept name (<=24 chars).`,
    `- Discovery pitchKo & whyItWorksKo: crisp, natural Korean editorial sentences.`,
    `- Discovery possibleFormsKo: concise Korean form labels matching possibleForms.`,
    `Return STRICT JSON with exact IDs preserved:`,
    `{"atoms":[{"id":"...","labelKo":"...","summaryKo":"..."}],"discoveries":[{"id":"...","titleKo":"...","pitchKo":"...","whyItWorksKo":"...","possibleFormsKo":["..."]}]}`,
    `\nAtoms:\n${JSON.stringify(missingAtoms.map((a) => ({ id: a.id, label: a.label, summary: a.summary, category: a.category })))}`,
    `\nDiscoveries:\n${JSON.stringify(missingDiscoveries.map((d) => ({ id: d.id, title: d.title, pitch: d.pitch, whyItWorks: d.why_it_works, possibleForms: d.possible_forms })))}`,
  ].join("\n");

  const gemini = await generateGeminiJson<{
    atoms?: Array<{ id?: string; labelKo?: string; summaryKo?: string }>;
    discoveries?: Array<{
      id?: string;
      titleKo?: string;
      pitchKo?: string;
      whyItWorksKo?: string;
      possibleFormsKo?: string[];
    }>;
  }>({
    prompt,
    temperature: 0.5,
    timeoutMs: 25_000,
    ignoreEnvModel: true,
    models: ["gemini-3-flash-preview"],
  });

  if (!gemini) {
    throw new Error("Gemini did not return a valid Korean backfill payload.");
  }

  let updatedAtoms = 0;
  for (const row of gemini.data.atoms ?? []) {
    const id = typeof row.id === "string" ? row.id.trim() : "";
    const labelKo = cleanOptionalText(row.labelKo, 28);
    const summaryKo = cleanOptionalText(row.summaryKo, 150);
    if (!id || !labelKo || !summaryKo) continue;
    const { error } = await supabase
      .from("atoms")
      .update({ label_ko: labelKo, summary_ko: summaryKo })
      .eq("id", id);
    if (!error) updatedAtoms++;
  }

  let updatedDiscoveries = 0;
  for (const row of gemini.data.discoveries ?? []) {
    const id = typeof row.id === "string" ? row.id.trim() : "";
    const titleKo = cleanOptionalText(row.titleKo, 64);
    const pitchKo = cleanOptionalText(row.pitchKo, 220);
    const whyItWorksKo = cleanOptionalText(row.whyItWorksKo, 220);
    const possibleFormsKo = Array.isArray(row.possibleFormsKo)
      ? row.possibleFormsKo.map((f) => String(f).trim()).filter(Boolean).slice(0, 4)
      : [];
    if (!id || !titleKo || !pitchKo || !whyItWorksKo) continue;
    const { error } = await supabase
      .from("discoveries")
      .update({
        title_ko: titleKo,
        pitch_ko: pitchKo,
        why_it_works_ko: whyItWorksKo,
        possible_forms_ko: possibleFormsKo,
      })
      .eq("id", id);
    if (!error) updatedDiscoveries++;
  }

  await supabase
    .from("packs")
    .update({
      etag: `W/"${chosenPackId}-ko-${Date.now().toString(36)}"`,
      updated_at: new Date().toISOString(),
    })
    .eq("id", chosenPackId);

  return {
    status: "completed",
    modelUsed: gemini.model,
    updatedAtoms,
    updatedDiscoveries,
    packsTouched: [chosenPackId],
    remainingPacks,
  };
}

function distillDeterministically(candidate: CandidateRow): DistilledAtom {
  const cleanTitle = decodeBasicEntities(candidate.raw_title)
    .replace(/https?:\/\/\S+/gi, " ")
    .replace(/[^a-zA-Z0-9\s-]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
  const words = cleanTitle.split(/\s+/).filter((w) => w.length >= 2).slice(0, 3);
  const label = words.join(" ") || "Fresh Signal";
  const slug = `daily_${label.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "")}`;
  const cleanExcerpt = decodeBasicEntities(candidate.raw_excerpt)
    .replace(/https?:\/\/\S+/gi, "")
    .replace(/\bwww\.\S+/gi, "")
    .replace(/\s+/g, " ")
    .trim();
  const summary =
    cleanExcerpt.length >= 24
      ? cleanExcerpt.slice(0, 140)
      : `Distilled cultural signal exploring ${label.toLowerCase()}.`;

  return {
    candidateId: candidate.id,
    id: slug,
    label,
    labelKo: null,
    summary,
    summaryKo: null,
    category: "concept",
    rarity: "rare",
    sourceName: candidate.source_channel,
    sourceUrl: candidate.source_url,
    tags: [
      "daily_drop",
      candidate.source_channel.toLowerCase().replace(/\s+/g, "_"),
    ],
    novelty: 0.72,
  };
}

function decodeBasicEntities(text: string): string {
  return text
    .replace(/&#x2F;/gi, "/")
    .replace(/&#x27;|&#39;/gi, "'")
    .replace(/&quot;/gi, '"')
    .replace(/&amp;/gi, "&")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">");
}

function hasNoisyUrlOrHtml(text: string): boolean {
  return /(?:https?:\/\/|\bwww\.|&#x[0-9a-f]+;|&#\d+;|&(?:amp|lt|gt|quot);)/i.test(
    text,
  );
}

function timingSafeEqual(a: string, b: string): boolean {
  const encoder = new TextEncoder();
  const aBytes = encoder.encode(a);
  const bBytes = encoder.encode(b);
  if (aBytes.length !== bBytes.length) return false;
  let diff = 0;
  for (let i = 0; i < aBytes.length; i++) {
    diff |= aBytes[i] ^ bBytes[i];
  }
  return diff === 0;
}
