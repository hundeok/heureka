export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, if-none-match, x-refinery-secret",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

export async function computeWeakEtag(payload: string): Promise<string> {
  const bytes = new TextEncoder().encode(payload);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  const hex = Array.from(new Uint8Array(digest))
    .slice(0, 12)
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
  return `W/"${hex}"`;
}

export async function jsonResponseWithEtag(
  req: Request,
  body: unknown,
  cacheControl = "public, max-age=120, stale-while-revalidate=600",
): Promise<Response> {
  const serialized = JSON.stringify(body);
  const etag = await computeWeakEtag(serialized);
  const ifNoneMatch = req.headers.get("if-none-match")?.trim();
  if (ifNoneMatch && ifNoneMatch === etag) {
    return new Response(null, {
      status: 304,
      headers: {
        ...corsHeaders,
        ETag: etag,
        "Cache-Control": cacheControl,
      },
    });
  }
  return new Response(serialized, {
    status: 200,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json; charset=utf-8",
      ETag: etag,
      "Cache-Control": cacheControl,
    },
  });
}

export function jsonError(status: number, message: string): Response {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json; charset=utf-8",
    },
  });
}
