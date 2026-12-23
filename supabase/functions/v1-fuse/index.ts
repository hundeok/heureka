import { generateGeminiJson } from "../_shared/gemini.ts";
import { corsHeaders, jsonError } from "../_shared/http.ts";
import { createServiceClient } from "../_shared/supabase.ts";

interface FuseRequest {
  cacheKey?: string;
  language?: string;
  generation?: number;
  ingredients?: string[];
  seedTitle?: string;
  seedPitch?: string;
}

interface GeminiFusePayload {
  title?: string;
  pitch?: string;
  whyItWorks?: string;
  possibleForms?: string[];
  tags?: string[];
}

/**
 * Cached live Gen 2+ / uncurated collision synthesizer (`POST /v1/fuse`).
 *
 * 1. Checks `public.synthesized_fusions` by normalized `cacheKey` (40ms hit, 0 LLM cost).
 * 2. On cache miss, invokes billing-unlinked free-tier Gemini 3.5 Flash-Lite
 *    (`GEMINI_API_KEY`) to craft a crisp, editorial EN or KO concept card.
 * 3. Persists to Postgres cache and returns JSON. Degrades cleanly with 204 if
 *    Gemini is temporarily rate-limited so clients keep their 0ms local draft.
 */
Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonError(405, "Method not allowed. Use POST.");
  }

  try {
    const body = (await req.json()) as FuseRequest;
    const rawKey = (body.cacheKey ?? "").trim();
    const ingredients = Array.isArray(body.ingredients)
      ? body.ingredients
          .filter((v): v is string => typeof v === "string")
          .map((v) => v.trim())
          .filter((v) => v.length > 0 && v.length <= 60)
          .slice(0, 4)
      : [];

    if (!rawKey || rawKey.length > 200 || ingredients.length === 0) {
      return jsonError(400, "Invalid fuse request payload.");
    }

    const language = body.language?.toLowerCase() === "ko" ? "ko" : "en";
    const generation = Math.max(1, Math.min(20, Math.floor(body.generation ?? 2)));
    const cacheKey = rawKey.toLowerCase();

    const supabase = createServiceClient();

    // 1. Check permanent Postgres cache first
    const { data: cached } = await supabase
      .from("synthesized_fusions")
      .select("title, pitch, why_it_works, possible_forms, tags, model_used")
      .eq("cache_key", cacheKey)
      .maybeSingle();

    if (cached && cached.title && cached.pitch && cached.why_it_works) {
      return new Response(
        JSON.stringify({
          title: cached.title,
          pitch: cached.pitch,
          whyItWorks: cached.why_it_works,
          possibleForms: cached.possible_forms ?? [],
          tags: cached.tags ?? [],
          modelUsed: cached.model_used,
          cached: true,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // 2. Cache miss -> single-call Gemini 3.5 Flash-Lite editorial distillation
    const seedTitle = (body.seedTitle ?? "").trim().slice(0, 80);
    const seedPitch = (body.seedPitch ?? "").trim().slice(0, 220);

    const prompt = language === "ko"
      ? [
          "당신은 HEUREKA(아이디어 충돌 창의성 게임)의 수석 에디터입니다.",
          "사용자가 하늘에서 여러 생각 구름을 충돌시켜 새로운 컨셉을 탄생시켰습니다.",
          `재료 개념: ${ingredients.join(" × ")}`,
          `세대: Gen ${generation}`,
          seedTitle ? `초안 제목: ${seedTitle}` : "",
          seedPitch ? `초안 설명: ${seedPitch}` : "",
          "",
          "직역체나 뻔한 템플릿 문구('진화된...', '융합한...')를 절대 쓰지 말고,",
          "읽자마자 머릿속에 장면이 그려지는 세련되고 간결한 한국어 에디토리얼 컨셉을 JSON으로 작성하세요.",
          'JSON 스키마: {"title":"2~5어절 임팩트 있는 한국어 제목","pitch":"1문장(45~85자) 구체적 핵심 컨셉","whyItWorks":"1~2문장(70~140자) 왜 이 조합이 매력적이고 작동하는지","possibleForms":["형태1","형태2","형태3"],"tags":["태그1","태그2","태그3"]}',
        ]
          .filter(Boolean)
          .join("\n")
      : [
          "You are the lead editorial curator for HEUREKA, a serene creativity game where ideas collide.",
          `Collided ingredients: ${ingredients.join(" × ")}`,
          `Generation: Gen ${generation}`,
          seedTitle ? `Draft title: ${seedTitle}` : "",
          seedPitch ? `Draft pitch: ${seedPitch}` : "",
          "",
          "Never use generic template phrasing like 'Evolved ...' or 'Mutates X by weaving in Y'.",
          "Craft one vivid, grounded, collectible editorial concept in crisp English JSON:",
          '{"title":"2-4 word poetic yet concrete title","pitch":"One vivid 12-22 word sentence describing the tangible product/experience","whyItWorks":"1-2 crisp sentences explaining the emotional and functional chemistry","possibleForms":["Form 1","Form 2","Form 3"],"tags":["tag1","tag2","tag3"]}',
        ]
          .filter(Boolean)
          .join("\n");

    // Lead with gemini-3-flash-preview (verified live in ~2-4s) so callers
    // never stall behind slower/unavailable fallback models.
    const ai = await generateGeminiJson<GeminiFusePayload>({
      prompt,
      temperature: 0.72,
      timeoutMs: 9000,
      ignoreEnvModel: true,
      models: [
        "gemini-3-flash-preview",
        "gemini-3.5-flash-lite",
        "gemini-3.5-flash",
      ],
    });

    if (
      !ai ||
      !ai.data.title?.trim() ||
      !ai.data.pitch?.trim() ||
      !ai.data.whyItWorks?.trim()
    ) {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    const title = ai.data.title.trim().slice(0, 72);
    const pitch = ai.data.pitch.trim().slice(0, 220);
    const whyItWorks = ai.data.whyItWorks.trim().slice(0, 320);
    const possibleForms = Array.isArray(ai.data.possibleForms)
      ? ai.data.possibleForms
          .filter((v): v is string => typeof v === "string")
          .map((v) => v.trim())
          .filter((v) => v.length > 0 && v.length <= 36)
          .slice(0, 3)
      : [];
    const tags = Array.isArray(ai.data.tags)
      ? ai.data.tags
          .filter((v): v is string => typeof v === "string")
          .map((v) => v.trim().replace(/^#/, "").toLowerCase())
          .filter((v) => v.length > 0 && v.length <= 24)
          .slice(0, 4)
      : [];

    // 3. Persist to cache (ignore race conflict)
    await supabase.from("synthesized_fusions").upsert({
      cache_key: cacheKey,
      language,
      generation,
      ingredients,
      title,
      pitch,
      why_it_works: whyItWorks,
      possible_forms: possibleForms,
      tags,
      model_used: ai.model,
    });

    return new Response(
      JSON.stringify({
        title,
        pitch,
        whyItWorks,
        possibleForms,
        tags,
        modelUsed: ai.model,
        cached: false,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (err) {
    return jsonError(
      500,
      err instanceof Error ? err.message : "Unexpected fusion error.",
    );
  }
});
