const VECTOR_DIM = 768;
const EMBEDDING_MODEL = "gemini-embedding-001";

export interface AtomEmbeddingInput {
  label: string;
  summary: string;
  category: string;
  tags: string[];
}

export interface BatchEmbeddingResult {
  vectors: number[][];
  mode: "gemini-batch" | "deterministic-fallback";
}

function formatEmbeddingText(input: AtomEmbeddingInput): string {
  return `${input.label} (${input.category}): ${input.summary} [${input.tags.join(", ")}]`;
}

/**
 * Generates 768-d unit-normalized embeddings for a batch of atoms in ONE single
 * `gemini-embedding-001:batchEmbedContents` HTTP request (keeping Free Tier RPM
 * usage minimal — 1 call/day for the entire daily refinery).
 * Falls back cleanly per-item or across the whole batch to deterministic local
 * semantic feature vectors on timeout, 429, or missing API key.
 */
export async function generateAtomEmbeddingsBatch(
  inputs: AtomEmbeddingInput[],
): Promise<BatchEmbeddingResult> {
  if (inputs.length === 0) {
    return { vectors: [], mode: "deterministic-fallback" };
  }

  const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim();
  if (geminiKey) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 18_000);
    try {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${EMBEDDING_MODEL}:batchEmbedContents`,
        {
          method: "POST",
          headers: {
            "x-goog-api-key": geminiKey,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            requests: inputs.map((input) => ({
              model: `models/${EMBEDDING_MODEL}`,
              content: { parts: [{ text: formatEmbeddingText(input) }] },
              outputDimensionality: VECTOR_DIM,
            })),
          }),
          signal: controller.signal,
        },
      );

      if (response.ok) {
        const payload = (await response.json()) as {
          embeddings?: Array<{ values?: number[] }>;
        };
        const list = payload.embeddings;
        if (Array.isArray(list) && list.length === inputs.length) {
          const vectors = list.map((item, idx) => {
            const values = item?.values;
            if (Array.isArray(values) && values.length === VECTOR_DIM) {
              return normalizeVector(values);
            }
            return deterministicFeatureEmbedding(inputs[idx]);
          });
          return { vectors, mode: "gemini-batch" };
        }
      }
    } catch {
      // Fall through cleanly to deterministic feature embeddings.
    } finally {
      clearTimeout(timer);
    }
  }

  return {
    vectors: inputs.map((input) => deterministicFeatureEmbedding(input)),
    mode: "deterministic-fallback",
  };
}

/**
 * Generates a single 768-d unit-normalized embedding.
 * Uses Gemini `gemini-embedding-001` (`outputDimensionality: 768`, passed via
 * `x-goog-api-key` header) when `GEMINI_API_KEY` is configured in Supabase
 * Secrets, and falls back deterministically to a hashed semantic feature vector
 * so pgvector dedup and similarity queries work seamlessly offline or on 429.
 */
export async function generateAtomEmbedding(
  input: AtomEmbeddingInput,
): Promise<number[]> {
  const geminiKey = Deno.env.get("GEMINI_API_KEY")?.trim();
  if (geminiKey) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 12_000);
    try {
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${EMBEDDING_MODEL}:embedContent`,
        {
          method: "POST",
          headers: {
            "x-goog-api-key": geminiKey,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            model: `models/${EMBEDDING_MODEL}`,
            content: { parts: [{ text: formatEmbeddingText(input) }] },
            outputDimensionality: VECTOR_DIM,
          }),
          signal: controller.signal,
        },
      );
      if (response.ok) {
        const payload = (await response.json()) as {
          embedding?: { values?: number[] };
        };
        const values = payload.embedding?.values;
        if (Array.isArray(values) && values.length === VECTOR_DIM) {
          return normalizeVector(values);
        }
      }
    } catch {
      // Fall through cleanly to deterministic local semantic hashing.
    } finally {
      clearTimeout(timer);
    }
  }
  return deterministicFeatureEmbedding(input);
}

export function deterministicFeatureEmbedding(
  input: AtomEmbeddingInput,
): number[] {
  const vec = new Float64Array(VECTOR_DIM);
  const tokens: Array<[string, number]> = [
    [`cat:${input.category.toLowerCase()}`, 3.0],
    ...input.tags.map((t) => [`tag:${t.toLowerCase()}`, 2.0] as [string, number]),
    ...tokenize(input.label).map((w) => [`lbl:${w}`, 1.8] as [string, number]),
    ...tokenize(input.summary).map((w) => [`sum:${w}`, 0.7] as [string, number]),
  ];

  for (const [token, weight] of tokens) {
    const h1 = fnv1a(token, 2166136261);
    const h2 = fnv1a(token, 374761393);
    const idx1 = h1 % VECTOR_DIM;
    const idx2 = h2 % VECTOR_DIM;
    const sign1 = (h1 & 1) === 0 ? 1 : -1;
    const sign2 = (h2 & 1) === 0 ? 1 : -1;
    vec[idx1] += sign1 * weight;
    vec[idx2] += sign2 * weight * 0.5;
  }

  return normalizeVector(Array.from(vec));
}

export function toPgVectorLiteral(values: number[]): string {
  return `[${values.map((v) => v.toFixed(6)).join(",")}]`;
}

function tokenize(text: string): string[] {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, " ")
    .split(/\s+/)
    .filter((w) => w.length >= 3);
}

function fnv1a(value: string, seed: number): number {
  let hash = seed >>> 0;
  for (let i = 0; i < value.length; i++) {
    hash ^= value.charCodeAt(i);
    hash = Math.imul(hash, 16777619) >>> 0;
  }
  return hash >>> 0;
}

function normalizeVector(values: number[]): number[] {
  let sumSq = 0;
  for (const v of values) sumSq += v * v;
  const norm = Math.sqrt(sumSq);
  if (!Number.isFinite(norm) || norm <= 1e-12) {
    const fallback = new Array<number>(VECTOR_DIM).fill(0);
    fallback[0] = 1;
    return fallback;
  }
  return values.map((v) => v / norm);
}
