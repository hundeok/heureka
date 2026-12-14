import {
  generateAtomEmbedding,
  toPgVectorLiteral,
} from "../_shared/embedding.ts";
import { corsHeaders, jsonError } from "../_shared/http.ts";
import { createPublicClient, createServiceClient } from "../_shared/supabase.ts";

interface ExpandRequest {
  sourceAtomId?: string;
  sourceLabel?: string;
  sourceCategory?: string;
  visibleAtomIds?: string[];
  knownAtomIds?: string[];
  tasteWeights?: Record<string, number>;
  limit?: number;
}

interface ExpandedRow {
  id: string;
  label: string;
  summary: string;
  category: string;
  rarity: string;
  source_name: string;
  source_url: string;
  tags: string[];
  novelty: number;
  relation_type: string;
  score: number;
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

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonError(405, "Method not allowed. Use POST.");
  }

  try {
    const body = (await req.json()) as ExpandRequest;
    const sourceAtomId = body.sourceAtomId?.trim();
    if (!sourceAtomId) {
      return jsonError(400, "Missing required field: sourceAtomId");
    }

    const limit = Math.max(1, Math.min(4, Math.floor(body.limit ?? 2)));
    const excludeSet = new Set<string>([
      sourceAtomId,
      ...(Array.isArray(body.visibleAtomIds) ? body.visibleAtomIds : []),
      ...(Array.isArray(body.knownAtomIds) ? body.knownAtomIds : []),
    ]);

    const preferredCategories = Object.entries(body.tasteWeights ?? {})
      .filter(([cat, w]) => VALID_CATEGORIES.has(cat) && typeof w === "number" && w > 0)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 3)
      .map(([cat]) => cat);

    const supabase = createPublicClient();
    const { data: rpcRows, error: rpcError } = await supabase.rpc(
      "expand_atom_branch",
      {
        p_source_atom_id: sourceAtomId,
        p_exclude_ids: Array.from(excludeSet),
        p_preferred_categories: preferredCategories,
        p_limit: limit,
      },
    );

    if (rpcError) return jsonError(500, rpcError.message);

    const selected = ((rpcRows ?? []) as ExpandedRow[]).slice(0, limit);

    // Optional Stage 2 AI distillation boost: only runs if GEMINI_API_KEY is
    // configured in Supabase Edge Function secrets AND pgvector catalog returned
    // fewer fresh atoms than requested.
    const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim();
    if (selected.length < limit && geminiKey && body.sourceLabel) {
      const remaining = limit - selected.length;
      const generated = await distillAndPersistFreshAtoms({
        geminiKey,
        sourceAtomId,
        sourceLabel: body.sourceLabel,
        sourceCategory: body.sourceCategory ?? "concept",
        excludeIds: new Set([...excludeSet, ...selected.map((s) => s.id)]),
        limit: remaining,
      });
      selected.push(...generated);
    }

    const responsePayload = {
      atoms: selected.map((row) => ({
        id: row.id,
        label: row.label,
        summary: row.summary,
        category: row.category,
        rarity: row.rarity,
        sourceName: row.source_name,
        sourceUrl: row.source_url,
        tags: row.tags,
        relatedAtomIds: [sourceAtomId],
        novelty: row.novelty,
      })),
      edges: selected.map((row) => ({
        sourceAtomId,
        targetAtomId: row.id,
        type: row.relation_type,
        directionality: "bidirectional",
        weight: Math.min(1, Math.max(0.25, row.score)),
      })),
      discoveries: [],
    };

    return new Response(JSON.stringify(responsePayload), {
      status: 200,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json; charset=utf-8",
      },
    });
  } catch (error) {
    return jsonError(
      500,
      error instanceof Error ? error.message : "Failed to expand branch.",
    );
  }
});

async function distillAndPersistFreshAtoms(params: {
  geminiKey: string;
  sourceAtomId: string;
  sourceLabel: string;
  sourceCategory: string;
  excludeIds: Set<string>;
  limit: number;
}): Promise<ExpandedRow[]> {
  try {
    const prompt = [
      `Generate ${params.limit} crisp, evocative 1-to-3-word Idea Atoms conceptually adjacent to "${params.sourceLabel}" (${params.sourceCategory}) for a creativity game.`,
      `Return strict JSON array: [{"label": "...", "summary": "1 concise sentence", "category": "concept|desire|problem|mechanism|technology|worldview|emotion|visualMotif|medium|businessModel|constraint", "rarity": "common|rare", "sourceName": "domain/field", "tags": ["tag1","tag2"], "novelty": 0.65, "relationType": "enables|amplifies|contrasts|resembles|reflects|transforms"}].`,
    ].join(" ");

    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(params.geminiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }],
          generationConfig: { responseMimeType: "application/json" },
        }),
      },
    );
    if (!res.ok) return [];

    const data = (await res.json()) as {
      candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
    };
    const rawText = data.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!rawText) return [];
    const parsed = JSON.parse(rawText) as Array<Record<string, unknown>>;
    if (!Array.isArray(parsed)) return [];

    const serviceClient = createServiceClient();
    const created: ExpandedRow[] = [];

    for (const item of parsed.slice(0, params.limit)) {
      const label = String(item.label ?? "").trim();
      const summary = String(item.summary ?? "").trim();
      const category = String(item.category ?? "concept").trim();
      if (!label || !summary || !VALID_CATEGORIES.has(category)) continue;

      const slug = `live_${label.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "")}`;
      if (!slug || params.excludeIds.has(slug)) continue;

      const tags = Array.isArray(item.tags)
        ? item.tags.map((t) => String(t).trim()).filter(Boolean).slice(0, 4)
        : ["living_world"];
      const embedding = await generateAtomEmbedding({
        label,
        summary,
        category,
        tags,
      });

      // Stage 3 pgvector cosine deduplication (reject near-duplicates >= 0.88)
      const { data: similar } = await serviceClient.rpc("match_similar_atoms", {
        p_query_embedding: toPgVectorLiteral(embedding),
        p_match_threshold: 0.88,
        p_match_count: 1,
        p_exclude_ids: [],
      });
      if (Array.isArray(similar) && similar.length > 0) continue;

      const novelty = Math.min(0.95, Math.max(0.2, Number(item.novelty ?? 0.65)));
      const rarity = item.rarity === "rare" ? "rare" : "common";
      const sourceName = String(item.sourceName ?? "Living Refinery").trim();
      const relationType = String(item.relationType ?? "enables").trim();

      created.push({
        id: slug,
        label,
        summary,
        category,
        rarity,
        source_name: sourceName,
        source_url: "",
        tags,
        novelty,
        relation_type: relationType,
        score: 0.78,
      });
    }
    return created;
  } catch {
    return [];
  }
}
