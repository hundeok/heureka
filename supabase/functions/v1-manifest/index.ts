import { corsHeaders, jsonError, jsonResponseWithEtag } from "../_shared/http.ts";
import { createPublicClient, getSupabaseUrl } from "../_shared/supabase.ts";

interface PackRow {
  id: string;
  name: string;
  description: string;
  version: string;
  schema_version: number;
  kind: string;
  target_base_pack_id: string | null;
  is_default: boolean;
  etag: string;
  published_at: string | null;
}

interface EventRow {
  id: string;
  title: string;
  subtitle: string;
  pack_id: string;
  kind: string;
  starts_at: string | null;
  ends_at: string | null;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "GET") {
    return jsonError(405, "Method not allowed. Use GET.");
  }

  try {
    const supabase = createPublicClient();
    const baseUrl = getSupabaseUrl();

    const [{ data: packsData, error: packsError }, { data: eventsData, error: eventsError }] =
      await Promise.all([
        supabase
          .from("packs")
          .select(
            "id, name, description, version, schema_version, kind, target_base_pack_id, is_default, etag, published_at",
          )
          .eq("is_published", true)
          .order("is_default", { ascending: false })
          .order("published_at", { ascending: false, nullsFirst: false }),
        supabase
          .from("world_events")
          .select("id, title, subtitle, pack_id, kind, starts_at, ends_at")
          .eq("is_active", true)
          .order("created_at", { ascending: false }),
      ]);

    if (packsError) return jsonError(500, packsError.message);
    if (eventsError) return jsonError(500, eventsError.message);

    const packs = (packsData ?? []) as PackRow[];
    if (packs.length === 0) {
      return jsonError(404, "No published universe packs found.");
    }

    const defaultPack = packs.find((p) => p.is_default) ?? packs[0];
    const packIds = new Set(packs.map((p) => p.id));
    const events = ((eventsData ?? []) as EventRow[]).filter((ev) =>
      packIds.has(ev.pack_id),
    );

    const manifestPayload = {
      manifestVersion: 2,
      defaultPackId: defaultPack.id,
      packs: packs.map((p) => ({
        id: p.id,
        name: p.name,
        description: p.description,
        version: p.version,
        schemaVersion: p.schema_version,
        kind: p.kind,
        remoteUrl: `${baseUrl}/functions/v1/v1-packs?id=${encodeURIComponent(p.id)}`,
        ...(p.etag ? { etag: p.etag } : {}),
        ...(p.target_base_pack_id
          ? { targetBasePackId: p.target_base_pack_id }
          : {}),
        ...(p.published_at ? { publishedAt: p.published_at } : {}),
      })),
      events: events.map((ev) => ({
        id: ev.id,
        title: ev.title,
        subtitle: ev.subtitle,
        packId: ev.pack_id,
        kind: ev.kind,
        ...(ev.starts_at ? { startsAt: ev.starts_at } : {}),
        ...(ev.ends_at ? { endsAt: ev.ends_at } : {}),
      })),
    };

    return await jsonResponseWithEtag(req, manifestPayload);
  } catch (error) {
    return jsonError(
      500,
      error instanceof Error ? error.message : "Failed to build manifest.",
    );
  }
});
