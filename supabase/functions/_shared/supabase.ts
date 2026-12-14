import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2.49.4";

export function getSupabaseUrl(): string {
  const url = Deno.env.get("SUPABASE_URL");
  if (!url) throw new Error("Missing SUPABASE_URL environment variable.");
  return url.replace(/\/$/, "");
}

export function createPublicClient(): SupabaseClient {
  const url = getSupabaseUrl();
  const key =
    Deno.env.get("SUPABASE_PUBLISHABLE_KEY") ??
    Deno.env.get("SUPABASE_ANON_KEY");
  if (!key) {
    throw new Error(
      "Missing SUPABASE_PUBLISHABLE_KEY / SUPABASE_ANON_KEY environment variable.",
    );
  }
  return createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export function createServiceClient(): SupabaseClient {
  const url = getSupabaseUrl();
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!serviceKey) {
    throw new Error("Missing SUPABASE_SERVICE_ROLE_KEY environment variable.");
  }
  return createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}
