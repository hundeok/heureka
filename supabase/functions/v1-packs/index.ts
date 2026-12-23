import { corsHeaders, jsonError, jsonResponseWithEtag } from "../_shared/http.ts";
import { createPublicClient } from "../_shared/supabase.ts";

interface AtomRow {
  id: string;
  label: string;
  label_ko: string | null;
  summary: string;
  summary_ko: string | null;
  category: string;
  rarity: string;
  source_name: string;
  source_url: string;
  tags: string[];
  novelty: number;
}

interface EdgeRow {
  source_atom_id: string;
  target_atom_id: string;
  type: string;
  directionality: string;
  weight: number;
}

interface DiscoveryRow {
  id: string;
  atom_a_id: string;
  atom_b_id: string;
  title: string;
  title_ko: string | null;
  pitch: string;
  pitch_ko: string | null;
  why_it_works: string;
  why_it_works_ko: string | null;
  tags: string[];
  possible_forms: string[];
  possible_forms_ko: string[] | null;
  novelty_score: number;
  feasibility_score: number;
  origin_type: string;
  mutations: unknown[];
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "GET") {
    return jsonError(405, "Method not allowed. Use GET.");
  }

  try {
    const url = new URL(req.url);
    const queryId = url.searchParams.get("id")?.trim();
    const pathSegments = url.pathname.split("/").filter(Boolean);
    const tail = pathSegments[pathSegments.length - 1];
    const packId =
      queryId && queryId.length > 0
        ? queryId
        : tail && tail !== "v1-packs"
          ? decodeURIComponent(tail)
          : "";

    if (!packId) {
      return jsonError(400, "Missing required query parameter: id");
    }

    const supabase = createPublicClient();
    const { data: packRow, error: packError } = await supabase
      .from("packs")
      .select("id, name, description, version, schema_version, kind, published_at")
      .eq("id", packId)
      .eq("is_published", true)
      .maybeSingle();

    if (packError) return jsonError(500, packError.message);
    if (!packRow) return jsonError(404, `Pack "${packId}" not found.`);

    const [atomsRes, edgesRes, discoveriesRes] = await Promise.all([
      supabase
        .from("atoms")
        .select(
          "id, label, label_ko, summary, summary_ko, category, rarity, source_name, source_url, tags, novelty",
        )
        .eq("pack_id", packId)
        .eq("is_published", true)
        .order("id", { ascending: true }),
      supabase
        .from("atom_edges")
        .select("source_atom_id, target_atom_id, type, directionality, weight")
        .eq("pack_id", packId)
        .order("weight", { ascending: false }),
      supabase
        .from("discoveries")
        .select(
          "id, atom_a_id, atom_b_id, title, title_ko, pitch, pitch_ko, why_it_works, why_it_works_ko, tags, possible_forms, possible_forms_ko, novelty_score, feasibility_score, origin_type, mutations",
        )
        .eq("pack_id", packId)
        .order("id", { ascending: true }),
    ]);

    if (atomsRes.error) return jsonError(500, atomsRes.error.message);
    if (edgesRes.error) return jsonError(500, edgesRes.error.message);
    if (discoveriesRes.error) return jsonError(500, discoveriesRes.error.message);

    const atoms = (atomsRes.data ?? []) as AtomRow[];
    const edges = (edgesRes.data ?? []) as EdgeRow[];
    const discoveries = (discoveriesRes.data ?? []) as DiscoveryRow[];

    const atomIdSet = new Set(atoms.map((a) => a.id));
    const relatedMap = new Map<string, string[]>();
    for (const edge of edges) {
      if (!atomIdSet.has(edge.source_atom_id) || !atomIdSet.has(edge.target_atom_id)) {
        continue;
      }
      const list = relatedMap.get(edge.source_atom_id) ?? [];
      if (!list.includes(edge.target_atom_id)) list.push(edge.target_atom_id);
      relatedMap.set(edge.source_atom_id, list);
      if (edge.directionality === "bidirectional") {
        const rev = relatedMap.get(edge.target_atom_id) ?? [];
        if (!rev.includes(edge.source_atom_id)) rev.push(edge.source_atom_id);
        relatedMap.set(edge.target_atom_id, rev);
      }
    }

    const packPayload = {
      id: packRow.id,
      name: packRow.name,
      description: packRow.description,
      version: packRow.version,
      schemaVersion: packRow.schema_version,
      kind: packRow.kind,
      ...(packRow.published_at ? { publishedAt: packRow.published_at } : {}),
      atoms: atoms.map((a) => ({
        id: a.id,
        label: a.label,
        ...(a.label_ko ? { labelKo: a.label_ko } : {}),
        summary: a.summary,
        ...(a.summary_ko ? { summaryKo: a.summary_ko } : {}),
        category: a.category,
        rarity: a.rarity,
        sourceName: a.source_name,
        sourceUrl: a.source_url,
        tags: a.tags,
        relatedAtomIds: relatedMap.get(a.id) ?? [],
        novelty: a.novelty,
      })),
      edges: edges
        .filter(
          (e) =>
            atomIdSet.has(e.source_atom_id) && atomIdSet.has(e.target_atom_id),
        )
        .map((e) => ({
          sourceAtomId: e.source_atom_id,
          targetAtomId: e.target_atom_id,
          type: e.type,
          directionality: e.directionality,
          weight: e.weight,
        })),
      discoveries: discoveries
        .filter((d) => atomIdSet.has(d.atom_a_id) && atomIdSet.has(d.atom_b_id))
        .map((d) => ({
          id: d.id,
          atomIds: [d.atom_a_id, d.atom_b_id],
          title: d.title,
          ...(d.title_ko ? { titleKo: d.title_ko } : {}),
          pitch: d.pitch,
          ...(d.pitch_ko ? { pitchKo: d.pitch_ko } : {}),
          whyItWorks: d.why_it_works,
          ...(d.why_it_works_ko ? { whyItWorksKo: d.why_it_works_ko } : {}),
          tags: d.tags,
          possibleForms: d.possible_forms,
          ...(Array.isArray(d.possible_forms_ko) &&
          d.possible_forms_ko.length > 0
            ? { possibleFormsKo: d.possible_forms_ko }
            : {}),
          noveltyScore: d.novelty_score,
          feasibilityScore: d.feasibility_score,
          originType: d.origin_type,
          mutations: Array.isArray(d.mutations) ? d.mutations : [],
        })),
    };

    return await jsonResponseWithEtag(
      req,
      packPayload,
      "public, max-age=300, stale-while-revalidate=3600",
    );
  } catch (error) {
    return jsonError(
      500,
      error instanceof Error ? error.message : "Failed to serve pack.",
    );
  }
});
