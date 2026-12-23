const DEFAULT_MODEL_CHAIN = [
  "gemini-3.5-flash-lite",
  "gemini-3.5-flash",
  "gemini-3-flash-preview",
];

export interface GeminiJsonResult<T> {
  data: T;
  model: string;
}

/**
 * Calls the Gemini REST API using `x-goog-api-key` header (never URL query
 * strings) with automatic model fallback and strict JSON extraction.
 * Returns null if `GEMINI_API_KEY` is unset or every fallback model fails.
 */
export async function generateGeminiJson<T>(params: {
  prompt: string;
  temperature?: number;
  timeoutMs?: number;
  apiKey?: string;
  models?: string[];
  ignoreEnvModel?: boolean;
  thinkingLevel?: "minimal" | "low" | "medium" | "high";
}): Promise<GeminiJsonResult<T> | null> {
  const apiKey = (params.apiKey ?? Deno.env.get("GEMINI_API_KEY") ?? "").trim();
  if (!apiKey) return null;

  const baseChain = params.models && params.models.length > 0
    ? params.models
    : DEFAULT_MODEL_CHAIN;
  const preferred = params.ignoreEnvModel
    ? undefined
    : Deno.env.get("GEMINI_MODEL")?.trim();
  const models = preferred
    ? [preferred, ...baseChain.filter((m) => m !== preferred)]
    : baseChain;

  const timeoutMs = params.timeoutMs ?? 25_000;

  for (const model of models) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`,
        {
          method: "POST",
          headers: {
            "x-goog-api-key": apiKey,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            contents: [{ parts: [{ text: params.prompt }] }],
            generationConfig: {
              responseMimeType: "application/json",
              temperature: params.temperature ?? 0.65,
              ...(params.thinkingLevel && model.startsWith("gemini-3")
                ? { thinkingConfig: { thinkingLevel: params.thinkingLevel } }
                : {}),
            },
          }),
          signal: controller.signal,
        },
      );

      if (!response.ok) {
        console.warn(`gemini_http_${response.status}:${model}`);
        // Retry next model in chain on transient quota/availability/deprecation codes.
        if (
          response.status === 404 ||
          response.status === 429 ||
          response.status === 500 ||
          response.status === 503
        ) {
          continue;
        }
        return null;
      }

      const payload = (await response.json()) as {
        candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
      };
      const rawText = payload.candidates?.[0]?.content?.parts
        ?.map((p) => p.text ?? "")
        .join("")
        .trim();
      if (!rawText) continue;

      const parsed = parseStrictJson<T>(rawText);
      if (parsed !== null) {
        return { data: parsed, model };
      }
    } catch (err) {
      console.warn(
        `gemini_error:${model}:${err instanceof Error ? err.name : "unknown"}`,
      );
      // Network/timeout error on this model -> try next model in fallback chain.
    } finally {
      clearTimeout(timer);
    }
  }

  return null;
}

function parseStrictJson<T>(raw: string): T | null {
  try {
    return JSON.parse(raw) as T;
  } catch {
    // Strip optional ```json ... ``` wrapper if a model emits markdown fences.
    const fenced = raw
      .replace(/^```(?:json)?\s*/i, "")
      .replace(/\s*```$/, "")
      .trim();
    try {
      return JSON.parse(fenced) as T;
    } catch {
      return null;
    }
  }
}
