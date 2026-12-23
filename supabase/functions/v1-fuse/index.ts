import { generateGeminiJson } from "../_shared/gemini.ts";
import { corsHeaders, jsonError } from "../_shared/http.ts";
import { createServiceClient } from "../_shared/supabase.ts";

interface FuseRequest {
  cacheKey?: string;
  mode?: string;
  language?: string;
  generation?: number;
  ingredients?: string[];
  seedTitle?: string;
  seedPitch?: string;
}

interface FuseMutationPayload {
  axis?: string;
  label?: string;
  title?: string;
  pitch?: string;
  whyItWorks?: string;
  possibleForms?: string[];
}

interface GeminiFusePayload {
  title?: string;
  pitch?: string;
  whyItWorks?: string;
  possibleForms?: string[];
  tags?: string[];
}

interface GeminiMutationsPayload {
  mutations?: FuseMutationPayload[];
}

const VALID_MUTATION_AXES = new Set([
  "smaller",
  "game",
  "stranger",
  "physical",
  "social",
  "soloBuildable",
  "withoutAi",
]);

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
    const mode = body.mode?.toLowerCase() === "mutations" ? "mutations" : "main";
    const generation = Math.max(1, Math.min(20, Math.floor(body.generation ?? 2)));
    const cacheKey = rawKey.toLowerCase();

    const supabase = createServiceClient();

    // 1. Check permanent Postgres cache first
    const { data: cached } = await supabase
      .from("synthesized_fusions")
      .select(
        "title, pitch, why_it_works, possible_forms, tags, mutations, model_used",
      )
      .eq("cache_key", cacheKey)
      .maybeSingle();

    if (mode === "mutations") {
      if (cached && Array.isArray(cached.mutations) && cached.mutations.length > 0) {
        return new Response(
          JSON.stringify({
            mutations: cached.mutations,
            modelUsed: cached.model_used,
            cached: true,
          }),
          {
            status: 200,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }

      const baseTitle = (cached?.title ?? body.seedTitle ?? "").trim().slice(0, 80);
      const basePitch = (cached?.pitch ?? body.seedPitch ?? "").trim().slice(0, 220);
      const baseForms = Array.isArray(cached?.possible_forms)
        ? (cached.possible_forms as string[])
        : [];
      const baseTags = Array.isArray(cached?.tags) ? (cached.tags as string[]) : [];

      const mutPrompt = language === "ko"
        ? [
            "당신은 HEUREKA(아이디어 충돌 게임)의 수석 에디터입니다.",
            `원본 컨셉: ${baseTitle || ingredients.join(" × ")}`,
            basePitch ? `설명: ${basePitch}` : "",
            `재료: ${ingredients.join(" × ")}`,
            "위 컨셉을 3가지 축(smaller, game, stranger)으로 날카롭게 변주한 JSON을 반환하세요. 뻔한 접두어('1분 ...', '낯선 ...') 금지.",
            '{"mutations":[{"axis":"smaller","label":"더 작고 가볍게","title":"초경량 변주 제목","pitch":"1문장","whyItWorks":"1문장","possibleForms":["형태1","형태2"]},{"axis":"game","label":"게임으로 바꾸기","title":"놀이화 변주 제목","pitch":"1문장","whyItWorks":"1문장","possibleForms":["형태1","형태2"]},{"axis":"stranger","label":"더 기묘하게","title":"기묘한 변주 제목","pitch":"1문장","whyItWorks":"1문장","possibleForms":["형태1","형태2"]}]}',
          ]
            .filter(Boolean)
            .join("\n")
        : [
            "You are the lead editorial curator for HEUREKA.",
            `Base concept: ${baseTitle || ingredients.join(" × ")}`,
            basePitch ? `Pitch: ${basePitch}` : "",
            `Ingredients: ${ingredients.join(" × ")}`,
            "Craft 3 bespoke mutations (smaller, game, stranger) in crisp English JSON (no generic prefixes):",
            '{"mutations":[{"axis":"smaller","label":"Make it smaller","title":"Tiny title","pitch":"1 sentence","whyItWorks":"1 sentence","possibleForms":["Form 1","Form 2"]},{"axis":"game","label":"Make it a game","title":"Game title","pitch":"1 sentence","whyItWorks":"1 sentence","possibleForms":["Form 1","Form 2"]},{"axis":"stranger","label":"Make it stranger","title":"Uncanny title","pitch":"1 sentence","whyItWorks":"1 sentence","possibleForms":["Form 1","Form 2"]}]}',
          ]
            .filter(Boolean)
            .join("\n");

      const mutAi = await generateGeminiJson<GeminiMutationsPayload>({
        prompt: mutPrompt,
        temperature: 0.72,
        timeoutMs: 7500,
        ignoreEnvModel: true,
        thinkingLevel: "minimal",
        models: [
          "gemini-3.5-flash-lite",
          "gemini-3-flash-preview",
          "gemini-3.5-flash",
        ],
      });

      const mutations = normalizeMutations(
        mutAi?.data.mutations,
        baseForms,
        baseTags,
      );
      if (mutations.length === 0) {
        return new Response(null, { status: 204, headers: corsHeaders });
      }

      if (cached) {
        await supabase
          .from("synthesized_fusions")
          .update({ mutations })
          .eq("cache_key", cacheKey);
      }

      return new Response(
        JSON.stringify({
          mutations,
          modelUsed: mutAi?.model ?? "gemini-3-flash-preview",
          cached: false,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    if (cached && cached.title && cached.pitch && cached.why_it_works) {
      return new Response(
        JSON.stringify({
          title: cached.title,
          pitch: cached.pitch,
          whyItWorks: cached.why_it_works,
          possibleForms: cached.possible_forms ?? [],
          tags: cached.tags ?? [],
          mutations: Array.isArray(cached.mutations) ? cached.mutations : [],
          modelUsed: cached.model_used,
          cached: true,
        }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    // 2. Cache miss (mode: "main") -> ultra-fast main-card-only Gemini call (~140 tokens)
    const seedTitle = (body.seedTitle ?? "").trim().slice(0, 80);
    const seedPitch = (body.seedPitch ?? "").trim().slice(0, 220);

    const prompt = language === "ko"
      ? [
          "당신은 HEUREKA(아이디어 충돌 창의성 게임)의 수석 에디터입니다.",
          `충돌 재료: ${ingredients.join(" × ")} (Gen ${generation})`,
          seedTitle ? `참고 초안: ${seedTitle}` : "",
          seedPitch ? `참고 맥락: ${seedPitch}` : "",
          "뻔한 템플릿('~의 결에 ~를 겹쳐', '진화된', '융합한')을 절대 쓰지 말고, 읽자마자 구체적인 제품·경험·장면이 떠오르는 간결한 한국어 에디토리얼 컨셉 JSON을 반환하세요.",
          '{"title":"2~5어절 임팩트 제목","pitch":"구체적 핵심 컨셉 1문장(45~85자)","whyItWorks":"이 조합이 실제로 매력적인 이유 1~2문장(65~130자)","possibleForms":["형태1","형태2","형태3"],"tags":["태그1","태그2","태그3"]}',
        ]
          .filter(Boolean)
          .join("\n")
      : [
          "You are the lead editorial curator for HEUREKA, a serene creativity game where ideas collide.",
          `Collided ingredients: ${ingredients.join(" × ")} (Gen ${generation})`,
          seedTitle ? `Draft: ${seedTitle}` : "",
          seedPitch ? `Context: ${seedPitch}` : "",
          "Never use generic template phrasing ('Evolved...', 'Weaving X into Y'). Craft one vivid, tangible editorial concept in crisp English JSON:",
          '{"title":"2-4 word concrete poetic title","pitch":"One vivid 12-22 word sentence describing the tangible product/experience","whyItWorks":"1-2 crisp sentences explaining the real chemistry","possibleForms":["Form 1","Form 2","Form 3"],"tags":["tag1","tag2","tag3"]}',
        ]
          .filter(Boolean)
          .join("\n");

    const ai = await generateGeminiJson<GeminiFusePayload>({
      prompt,
      temperature: 0.72,
      timeoutMs: 7000,
      ignoreEnvModel: true,
      thinkingLevel: "minimal",
      models: [
        "gemini-3.5-flash-lite",
        "gemini-3-flash-preview",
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

    // 3. Persist main card to cache immediately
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
      mutations: [],
      model_used: ai.model,
    });

    return new Response(
      JSON.stringify({
        title,
        pitch,
        whyItWorks,
        possibleForms,
        tags,
        mutations: [],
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

function normalizeMutations(
  raw: FuseMutationPayload[] | undefined,
  fallbackForms: string[],
  fallbackTags: string[],
) {
  if (!Array.isArray(raw)) return [];
  const seenAxes = new Set<string>();
  return raw
    .map((m) => {
      const axis = typeof m?.axis === "string" ? m.axis.trim() : "";
      const mTitle = typeof m?.title === "string" ? m.title.trim().slice(0, 64) : "";
      const mPitch = typeof m?.pitch === "string" ? m.pitch.trim().slice(0, 200) : "";
      const mWhy = typeof m?.whyItWorks === "string" ? m.whyItWorks.trim().slice(0, 220) : "";
      const mLabel = typeof m?.label === "string" ? m.label.trim().slice(0, 32) : "";
      if (!VALID_MUTATION_AXES.has(axis) || seenAxes.has(axis) || !mTitle || !mPitch || !mWhy) {
        return null;
      }
      seenAxes.add(axis);
      const mForms = Array.isArray(m.possibleForms)
        ? m.possibleForms
            .filter((v): v is string => typeof v === "string")
            .map((v) => v.trim())
            .filter((v) => v.length > 0 && v.length <= 32)
            .slice(0, 3)
        : [];
      return {
        axis,
        label: mLabel || axis,
        title: mTitle,
        pitch: mPitch,
        whyItWorks: mWhy,
        possibleForms: mForms.length > 0 ? mForms : fallbackForms.slice(0, 2),
        tags: fallbackTags,
      };
    })
    .filter((v): v is NonNullable<typeof v> => v !== null)
    .slice(0, 3);
}
