/// Compile-time configuration for HEUREKA Stage 2 remote sync & deep branching.
///
/// Supports either:
/// 1. Direct Supabase project URL (`--dart-define=HEUREKA_SUPABASE_URL=https://<ref>.supabase.co`
///    and `--dart-define=HEUREKA_SUPABASE_PUBLISHABLE_KEY=...`), automatically
///    routing to `/functions/v1/v1-manifest` and `/functions/v1/v1-expand`.
/// 2. Custom API base URL (`--dart-define=HEUREKA_API_BASE_URL=https://...`),
///    routing to `/v1/manifest` and `/v1/expand`.
///
/// Defaults to offline-only mode when neither URL is provided so Stage 1 /
/// offline runs make zero outbound network calls.
class LiveUniverseConfig {
  const LiveUniverseConfig({
    this.apiBaseUrl = _envBaseUrl,
    this.apiAnonKey = _envAnonKey,
    this.supabaseUrl = _envSupabaseUrl,
    this.supabasePublishableKey = _envSupabasePublishableKey,
  });

  static const String _envBaseUrl = String.fromEnvironment(
    'HEUREKA_API_BASE_URL',
  );
  static const String _envAnonKey = String.fromEnvironment(
    'HEUREKA_API_ANON_KEY',
  );
  static const String _envSupabaseUrl = String.fromEnvironment(
    'HEUREKA_SUPABASE_URL',
  );
  static const String _envSupabasePublishableKey = String.fromEnvironment(
    'HEUREKA_SUPABASE_PUBLISHABLE_KEY',
  );

  final String apiBaseUrl;
  final String apiAnonKey;
  final String supabaseUrl;
  final String supabasePublishableKey;

  bool get isSupabaseConfigured => supabaseUrl.trim().isNotEmpty;
  bool get isRemoteConfigured =>
      isSupabaseConfigured || apiBaseUrl.trim().isNotEmpty;

  String get _effectiveKey => supabasePublishableKey.trim().isNotEmpty
      ? supabasePublishableKey.trim()
      : apiAnonKey.trim();

  String get normalizedBaseUrl {
    final raw = isSupabaseConfigured ? supabaseUrl.trim() : apiBaseUrl.trim();
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  String get manifestUrl => isSupabaseConfigured
      ? '$normalizedBaseUrl/functions/v1/v1-manifest'
      : '$normalizedBaseUrl/v1/manifest';

  String get expandUrl => isSupabaseConfigured
      ? '$normalizedBaseUrl/functions/v1/v1-expand'
      : '$normalizedBaseUrl/v1/expand';

  String get fuseUrl => isSupabaseConfigured
      ? '$normalizedBaseUrl/functions/v1/v1-fuse'
      : '$normalizedBaseUrl/v1/fuse';

  Map<String, String> get defaultHeaders => {
    'Accept': 'application/json',
    if (_effectiveKey.isNotEmpty) 'Authorization': 'Bearer $_effectiveKey',
    if (_effectiveKey.isNotEmpty) 'apikey': _effectiveKey,
  };
}
