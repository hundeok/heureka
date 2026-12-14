/// Compile-time configuration for HEUREKA Stage 2 remote sync & deep branching.
///
/// Defaults to offline-only mode when `HEUREKA_API_BASE_URL` is omitted so
/// Stage 1 / offline runs make zero outbound network calls.
class LiveUniverseConfig {
  const LiveUniverseConfig({
    this.apiBaseUrl = _envBaseUrl,
    this.apiAnonKey = _envAnonKey,
  });

  static const String _envBaseUrl = String.fromEnvironment(
    'HEUREKA_API_BASE_URL',
  );
  static const String _envAnonKey = String.fromEnvironment(
    'HEUREKA_API_ANON_KEY',
  );

  final String apiBaseUrl;
  final String apiAnonKey;

  bool get isRemoteConfigured => apiBaseUrl.trim().isNotEmpty;

  String get normalizedBaseUrl {
    final trimmed = apiBaseUrl.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  String get manifestUrl => '$normalizedBaseUrl/v1/manifest';

  String get expandUrl => '$normalizedBaseUrl/v1/expand';

  Map<String, String> get defaultHeaders => {
    'Accept': 'application/json',
    if (apiAnonKey.trim().isNotEmpty) 'Authorization': 'Bearer $apiAnonKey',
    if (apiAnonKey.trim().isNotEmpty) 'apikey': apiAnonKey,
  };
}
