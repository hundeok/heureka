import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/live_universe_config.dart';
import '../../domain/entities/discovery.dart';

/// Result returned by live `POST /v1/fuse` synthesis enhancement.
class LiveFusionUpgrade {
  const LiveFusionUpgrade({
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.possibleForms,
    required this.tags,
    required this.cached,
  });

  final String title;
  final String pitch;
  final String whyItWorks;
  final List<String> possibleForms;
  final List<String> tags;
  final bool cached;
}

/// Optional live Gen 2+ / uncurated collision enhancement client (`POST /v1/fuse`).
///
/// Opens offline-first at 0ms using [CollisionGrammarResolver], then upgrades
/// non-blockingly when connected to Seoul Supabase (`heureka-free` Gemini 3.5
/// Flash-Lite + Postgres permanent cache = ₩0). Degrades silently to `null`
/// offline or on any timeout/error.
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

  Future<LiveFusionUpgrade?> enhance({
    required Discovery discovery,
    required List<String> ingredientLabels,
    required String languageCode,
  }) async {
    if (!config.isRemoteConfigured) return null;
    if (ingredientLabels.isEmpty) return null;

    try {
      final response = await _dio.post<String>(
        config.fuseUrl,
        data: json.encode({
          'cacheKey': '${languageCode.toLowerCase()}::${discovery.id}',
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
      return LiveFusionUpgrade(
        title: title.trim(),
        pitch: pitch.trim(),
        whyItWorks: why.trim(),
        possibleForms: rawForms is List
            ? rawForms
                  .whereType<String>()
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .take(3)
                  .toList(growable: false)
            : discovery.possibleForms,
        tags: rawTags is List
            ? rawTags
                  .whereType<String>()
                  .map((e) => e.trim().toLowerCase())
                  .where((e) => e.isNotEmpty)
                  .take(4)
                  .toList(growable: false)
            : discovery.tags,
        cached: decoded['cached'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}
