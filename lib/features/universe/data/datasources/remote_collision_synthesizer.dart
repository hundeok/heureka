import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/live_universe_config.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/discovery_lineage.dart';

/// Result returned by live `POST /v1/fuse` synthesis enhancement.
class LiveFusionUpgrade {
  const LiveFusionUpgrade({
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
    required this.tags,
    required this.cached,
    this.mutations = const [],
  });

  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
  final List<String> tags;
  final List<DiscoveryMutation> mutations;
  final bool cached;
}

/// Optional live Gen 2+ / uncurated collision enhancement client (`POST /v1/fuse`).
///
/// Supports drag-proximity speculative [prefetch] with in-flight deduplication
/// and in-memory result caching so repeated collisions resolve in 0ms and
/// magnetic-pull collisions feel nearly instantaneous.
class RemoteCollisionSynthesizer {
  RemoteCollisionSynthesizer({required this.config, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(milliseconds: 4000),
              receiveTimeout: const Duration(milliseconds: 11000),
              sendTimeout: const Duration(milliseconds: 3000),
            ),
          );

  final LiveUniverseConfig config;
  final Dio _dio;
  final Map<String, LiveFusionUpgrade> _memoryCache = {};
  final Map<String, Future<LiveFusionUpgrade?>> _inFlight = {};
  final Map<String, Future<List<DiscoveryMutation>>> _inFlightMutations = {};

  bool get isEnabled => config.isRemoteConfigured;

  /// Returns an instant in-memory cached upgrade if already fetched in this
  /// session (0ms).
  LiveFusionUpgrade? peekCached({
    required String discoveryId,
    required String languageCode,
  }) {
    return _memoryCache[_buildCacheKey(discoveryId, languageCode)];
  }

  /// Speculatively warms `POST /v1/fuse` while the user holds two clouds in
  /// magnetic proximity before releasing. Safe to call repeatedly (deduped).
  void prefetch({
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) {
    if (!config.isRemoteConfigured || ingredientLabels.isEmpty) return;
    final key = _buildCacheKey(discovery.id, languageCode);
    if (_memoryCache.containsKey(key) || _inFlight.containsKey(key)) return;
    unawaited(
      enhance(
        discovery: discovery,
        ingredientLabels: ingredientLabels,
        languageCode: languageCode,
      ),
    );
  }

  Future<LiveFusionUpgrade?> enhance({
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) async {
    if (!config.isRemoteConfigured) return null;
    if (ingredientLabels.isEmpty) return null;

    final key = _buildCacheKey(discovery.id, languageCode);
    final cached = _memoryCache[key];
    if (cached != null) return cached;

    final existing = _inFlight[key];
    if (existing != null) return existing;

    final future = _fetchRemote(
      cacheKey: key,
      discovery: discovery,
      ingredientLabels: ingredientLabels,
      languageCode: languageCode,
    );
    _inFlight[key] = future;
    try {
      final result = await future;
      if (result != null) {
        if (_memoryCache.length >= 64) {
          _memoryCache.remove(_memoryCache.keys.first);
        }
        _memoryCache[key] = result;
      }
      return result;
    } finally {
      if (identical(_inFlight[key], future)) {
        unawaited(_inFlight.remove(key));
      }
    }
  }

  Future<LiveFusionUpgrade?> _fetchRemote({
    required String cacheKey,
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) async {
    try {
      final response = await _dio.post<String>(
        config.fuseUrl,
        data: json.encode({
          'cacheKey': cacheKey,
          'mode': 'main',
          'language': languageCode.toLowerCase(),
          'generation': discovery.lineage?.generation ?? 1,
          'ingredients': ingredientLabels.take(4).toList(growable: false),
          'seedTitle': discovery.title,
          'seedPitch': discovery.pitch,
        }),
        options: Options(
          headers: {
            ...config.defaultHeaders,
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.plain,
        ),
      );

      final raw = response.data;
      if (response.statusCode != 200 || raw == null || raw.trim().isEmpty) {
        return null;
      }

      final Object? decoded = json.decode(raw);
      if (decoded is! Map) return null;
      final title = decoded['title'];
      final pitch = decoded['pitch'];
      final why = decoded['whyItWorks'];
      if (title is! String ||
          pitch is! String ||
          why is! String ||
          title.trim().isEmpty ||
          pitch.trim().isEmpty ||
          why.trim().isEmpty) {
        return null;
      }

      final rawForms = decoded['possibleForms'];
      final rawTags = decoded['tags'];
      final parsedForms = rawForms is List
          ? rawForms
                .whereType<String>()
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .take(3)
                .toList(growable: false)
          : discovery.possibleForms;
      final parsedTags = rawTags is List
          ? rawTags
                .whereType<String>()
                .map((e) => e.trim().toLowerCase())
                .where((e) => e.isNotEmpty)
                .take(4)
                .toList(growable: false)
          : discovery.tags;
      final parsedMutations = _parseMutations(
        decoded['mutations'],
        fallbackForms: parsedForms,
        fallbackTags: parsedTags,
      );

      return LiveFusionUpgrade(
        title: title.trim(),
        pitch: pitch.trim(),
        whyItWorks: why.trim(),
        possibleForms: parsedForms,
        tags: parsedTags,
        mutations: parsedMutations,
        cached: decoded['cached'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Silently fetches 3 bespoke AI mutations (`mode: "mutations"`) in the
  /// background while the user reads the main card, and caches them in memory
  /// + Postgres so subsequent sessions get everything in one hit.
  Future<List<DiscoveryMutation>> enhanceMutations({
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) async {
    if (!config.isRemoteConfigured || ingredientLabels.isEmpty) {
      return const [];
    }
    final key = _buildCacheKey(discovery.id, languageCode);
    final cachedMain = _memoryCache[key];
    if (cachedMain != null && cachedMain.mutations.isNotEmpty) {
      return cachedMain.mutations;
    }
    final existing = _inFlightMutations[key];
    if (existing != null) return existing;

    final future = _fetchRemoteMutations(
      cacheKey: key,
      discovery: discovery,
      ingredientLabels: ingredientLabels,
      languageCode: languageCode,
    );
    _inFlightMutations[key] = future;
    try {
      final mutations = await future;
      if (mutations.isNotEmpty && cachedMain != null) {
        _memoryCache[key] = LiveFusionUpgrade(
          title: cachedMain.title,
          pitch: cachedMain.pitch,
          whyItWorks: cachedMain.whyItWorks,
          possibleForms: cachedMain.possibleForms,
          tags: cachedMain.tags,
          mutations: mutations,
          cached: cachedMain.cached,
        );
      }
      return mutations;
    } finally {
      if (identical(_inFlightMutations[key], future)) {
        unawaited(_inFlightMutations.remove(key));
      }
    }
  }

  Future<List<DiscoveryMutation>> _fetchRemoteMutations({
    required String cacheKey,
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) async {
    try {
      final response = await _dio.post<String>(
        config.fuseUrl,
        data: json.encode({
          'cacheKey': cacheKey,
          'mode': 'mutations',
          'language': languageCode.toLowerCase(),
          'generation': discovery.lineage?.generation ?? 1,
          'ingredients': ingredientLabels.take(4).toList(growable: false),
          'seedTitle': discovery.title,
          'seedPitch': discovery.pitch,
        }),
        options: Options(
          headers: {
            ...config.defaultHeaders,
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.plain,
        ),
      );
      final raw = response.data;
      if (response.statusCode != 200 || raw == null || raw.trim().isEmpty) {
        return const [];
      }
      final Object? decoded = json.decode(raw);
      if (decoded is! Map) return const [];
      return _parseMutations(
        decoded['mutations'],
        fallbackForms: discovery.possibleForms,
        fallbackTags: discovery.tags,
      );
    } catch (_) {
      return const [];
    }
  }

  static String _buildCacheKey(String discoveryId, String languageCode) =>
      '${languageCode.toLowerCase()}::$discoveryId';

  static List<DiscoveryMutation> _parseMutations(
    Object? raw, {
    required List<String> fallbackForms,
    required List<String> fallbackTags,
  }) {
    if (raw is! List) return const [];
    final seen = <MutationAxis>{};
    final out = <DiscoveryMutation>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final axisName = item['axis'];
      final title = item['title'];
      final pitch = item['pitch'];
      final why = item['whyItWorks'];
      if (axisName is! String ||
          title is! String ||
          pitch is! String ||
          why is! String) {
        continue;
      }
      MutationAxis? axis;
      for (final candidate in MutationAxis.values) {
        if (candidate.name == axisName.trim()) {
          axis = candidate;
          break;
        }
      }
      if (axis == null || !seen.add(axis)) continue;
      final rawLabel = item['label'];
      final label = rawLabel is String && rawLabel.trim().isNotEmpty
          ? rawLabel.trim()
          : axis.name;
      final rawForms = item['possibleForms'];
      final forms = rawForms is List
          ? rawForms
                .whereType<String>()
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .take(3)
                .toList(growable: false)
          : fallbackForms;
      out.add(
        DiscoveryMutation(
          axis: axis,
          label: label,
          title: title.trim(),
          pitch: pitch.trim(),
          whyItWorks: why.trim(),
          possibleForms: forms.isNotEmpty ? forms : fallbackForms,
          tags: fallbackTags,
        ),
      );
    }
    return List<DiscoveryMutation>.unmodifiable(out);
  }
}
