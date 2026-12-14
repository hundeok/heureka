import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/live_universe_config.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/repositories/deep_branch_expander.dart';
import '../parsers/universe_pack_parser.dart';

/// Stage 2 on-demand deep-branch expansion client (`POST /v1/expand`).
///
/// Designed to plug directly into a Supabase Edge Function in Pass 9B while
/// degrading silently to [BranchExpansionResult.empty] when offline or
/// unconfigured so cloud interactions remain instantaneously smooth.
class RemoteDeepBranchExpander implements DeepBranchExpander {
  RemoteDeepBranchExpander({
    required this.config,
    Dio? dio,
    this.packParser = const UniversePackParser(),
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(milliseconds: 2200),
               receiveTimeout: const Duration(milliseconds: 2800),
               sendTimeout: const Duration(milliseconds: 2200),
             ),
           );

  final LiveUniverseConfig config;
  final Dio _dio;
  final UniversePackParser packParser;

  @override
  Future<BranchExpansionResult> expandBranch({
    required IdeaAtom sourceAtom,
    required Set<String> visibleAtomIds,
    required Set<String> knownAtomIds,
    required Map<IdeaCategory, double> tasteWeights,
    int limit = 2,
  }) async {
    if (!config.isRemoteConfigured || limit <= 0) {
      return BranchExpansionResult.empty;
    }

    try {
      final response = await _dio.post<String>(
        config.expandUrl,
        data: json.encode({
          'sourceAtomId': sourceAtom.id,
          'sourceLabel': sourceAtom.label,
          'sourceCategory': sourceAtom.category.name,
          'visibleAtomIds': visibleAtomIds.toList(growable: false),
          'knownAtomIds': knownAtomIds.take(120).toList(growable: false),
          'tasteWeights': {
            for (final entry in tasteWeights.entries)
              entry.key.name: entry.value,
          },
          'limit': limit.clamp(1, 4),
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
        return BranchExpansionResult.empty;
      }

      final Object? decoded = json.decode(raw);
      if (decoded is! Map) return BranchExpansionResult.empty;

      // Wrap fragment into a minimal schema-v2 envelope so UniversePackParser
      // validates every atom, edge, and discovery with identical strict rules.
      final rawAtoms = decoded['atoms'];
      final rawEdges = decoded['edges'];
      final rawDiscoveries = decoded['discoveries'];
      if (rawAtoms is! List || rawAtoms.isEmpty) {
        return BranchExpansionResult.empty;
      }

      final envelope = <String, Object?>{
        'id': 'branch_${sourceAtom.id}',
        'name': 'Expanded Branch',
        'description': 'Dynamic deep-branch expansion fragment.',
        'version': '2.0.0',
        'schemaVersion': 2,
        'kind': 'daily',
        'atoms': [
          {
            'id': sourceAtom.id,
            'label': sourceAtom.label,
            'category': sourceAtom.category.name,
            'rarity': sourceAtom.rarity.name,
            'summary': sourceAtom.summary,
            'sourceName': sourceAtom.sourceName,
            'sourceUrl': sourceAtom.sourceUrl,
            'tags': sourceAtom.tags,
            'relatedAtomIds': const <String>[],
            'novelty': sourceAtom.novelty,
          },
          ...rawAtoms,
        ],
        'edges': rawEdges is List ? rawEdges : const <Object?>[],
        'discoveries': rawDiscoveries is List
            ? rawDiscoveries
            : const <Object?>[],
      };

      final parsed = packParser.parse(envelope);
      final freshAtoms = parsed.atoms
          .where((atom) => atom.id != sourceAtom.id)
          .toList(growable: false);
      return BranchExpansionResult(
        atoms: freshAtoms,
        edges: parsed.edges,
        discoveries: parsed.discoveries,
        source: BranchExpansionSource.remote,
      );
    } catch (_) {
      return BranchExpansionResult.empty;
    }
  }
}
