import 'dart:convert';

import '../../../../core/debug/startup_profile_probe.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/atom_edge.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/universe_repository.dart';
import '../../domain/services/collision_grammar_resolver.dart';
import '../datasources/universe_asset_datasource.dart';
import '../parsers/pack_manifest_parser.dart';
import '../parsers/universe_pack_parser.dart';

export '../datasources/universe_asset_datasource.dart' show PackStringLoader;

class UniverseRepositoryImpl implements UniverseRepository {
  UniverseRepositoryImpl({
    PackStringLoader? loadString,
    UniverseAssetDataSource? dataSource,
    this.manifestParser = const PackManifestParser(),
    this.packParser = const UniversePackParser(),
    this.grammarResolver = const CollisionGrammarResolver(),
  }) : _dataSource =
           dataSource ?? UniverseAssetDataSource(loadString: loadString);

  final UniverseAssetDataSource _dataSource;
  final PackManifestParser manifestParser;
  final UniversePackParser packParser;
  final CollisionGrammarResolver grammarResolver;

  final Map<String, PackManifest> _manifestCacheByPath = {};
  final Map<String, Future<PackManifest>> _inFlightManifests = {};
  final Map<String, UniversePack> _packCacheByPath = {};
  final Map<String, Future<UniversePack>> _inFlightPacks = {};

  String? _activePackPath;
  UniversePack? _activePack;

  final Map<String, IdeaAtom> _atomById = {};
  final Map<String, List<AtomEdge>> _outgoingEdgesByAtomId = {};
  final Map<String, List<_WeightedNeighbor>> _neighborsByAtomId = {};
  final Map<String, AtomEdge> _edgeByPair = {};
  final Map<String, Discovery> _discoveryByPair = {};
  final Map<String, Discovery?> _synthesizedDiscoveryByPair = {};

  @override
  UniversePack? get activePack => _activePack;

  @override
  void clearCache() {
    _manifestCacheByPath.clear();
    _packCacheByPath.clear();
    _activePackPath = null;
    _activePack = null;
    _atomById.clear();
    _outgoingEdgesByAtomId.clear();
    _neighborsByAtomId.clear();
    _edgeByPair.clear();
    _discoveryByPair.clear();
    _synthesizedDiscoveryByPair.clear();
  }

  @override
  Future<PackManifest> loadManifest([
    String manifestPath = UniverseRepository.defaultManifestPath,
  ]) {
    final cached = _manifestCacheByPath[manifestPath];
    if (cached != null) return Future<PackManifest>.value(cached);

    final inFlight = _inFlightManifests[manifestPath];
    if (inFlight != null) return inFlight;

    final future = _readAndParseManifest(manifestPath);
    _inFlightManifests[manifestPath] = future;
    return future.whenComplete(() => _inFlightManifests.remove(manifestPath));
  }

  Future<PackManifest> _readAndParseManifest(String manifestPath) async {
    final jsonString = await _dataSource.readAsset(
      manifestPath,
      label: 'universe pack manifest',
    );
    try {
      final Object? decoded = json.decode(jsonString);
      final manifest = manifestParser.parse(decoded);
      _manifestCacheByPath[manifestPath] = manifest;
      return manifest;
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packParse,
        'The universe pack manifest has an invalid structure.',
        cause: error,
      );
    }
  }

  @override
  Future<UniversePack> loadDefaultPack([
    String manifestPath = UniverseRepository.defaultManifestPath,
  ]) async {
    final manifest = await loadManifest(manifestPath);
    return loadPack(manifest.defaultEntry.assetPath);
  }

  @override
  Future<UniversePack> loadPackById(
    String packId, [
    String manifestPath = UniverseRepository.defaultManifestPath,
  ]) async {
    final manifest = await loadManifest(manifestPath);
    final entry = manifest.entryById(packId);
    if (entry == null) {
      throw AppFailure(
        AppFailureCode.invalidPack,
        'Pack "$packId" was not found in the manifest.',
      );
    }
    return loadPack(entry.assetPath);
  }

  @override
  Future<UniversePack> loadPack(String assetPath) {
    final cached = _packCacheByPath[assetPath];
    if (cached != null) {
      _activatePack(assetPath, cached);
      return Future<UniversePack>.value(cached);
    }

    final inFlight = _inFlightPacks[assetPath];
    if (inFlight != null) {
      return inFlight.then((pack) {
        _activatePack(assetPath, pack);
        return pack;
      });
    }

    final future = _readAndParsePack(assetPath);
    _inFlightPacks[assetPath] = future;
    return future.whenComplete(() => _inFlightPacks.remove(assetPath));
  }

  Future<UniversePack> _readAndParsePack(String assetPath) async {
    final jsonString = await _dataSource.readAsset(
      assetPath,
      label: 'bundled universe pack',
    );
    StartupProfileProbe.mark('pack_read');

    try {
      final Object? decoded = json.decode(jsonString);
      StartupProfileProbe.mark('pack_decoded');
      final pack = packParser.parse(decoded);
      StartupProfileProbe.mark('pack_validated');
      _packCacheByPath[assetPath] = pack;
      _activatePack(assetPath, pack);
      StartupProfileProbe.mark('graph_indexes_ready');
      return pack;
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packParse,
        'The bundled universe pack has an invalid structure.',
        cause: error,
      );
    }
  }

  void _activatePack(String assetPath, UniversePack pack) {
    if (_activePackPath == assetPath && identical(_activePack, pack)) return;
    _buildIndexes(pack);
    _activePackPath = assetPath;
    _activePack = pack;
  }

  void _buildIndexes(UniversePack pack) {
    _atomById
      ..clear()
      ..addEntries(pack.atoms.map((atom) => MapEntry(atom.id, atom)));
    _outgoingEdgesByAtomId.clear();
    _neighborsByAtomId.clear();
    _edgeByPair.clear();
    _discoveryByPair.clear();
    _synthesizedDiscoveryByPair.clear();

    for (final edge in pack.edges) {
      _edgeByPair[_pairKey(edge.sourceAtomId, edge.targetAtomId)] = edge;
      _outgoingEdgesByAtomId.putIfAbsent(edge.sourceAtomId, () => []).add(edge);
      _neighborsByAtomId
          .putIfAbsent(edge.sourceAtomId, () => [])
          .add(_WeightedNeighbor(edge.targetAtomId, edge.weight));
      if (edge.directionality == EdgeDirectionality.bidirectional) {
        _neighborsByAtomId
            .putIfAbsent(edge.targetAtomId, () => [])
            .add(_WeightedNeighbor(edge.sourceAtomId, edge.weight));
      }
    }
    for (final neighbors in _neighborsByAtomId.values) {
      neighbors.sort((a, b) => b.weight.compareTo(a.weight));
    }
    for (final discovery in pack.discoveries) {
      _discoveryByPair[_pairKey(discovery.atomIds[0], discovery.atomIds[1])] =
          discovery;
    }
  }

  @override
  IdeaAtom? atomById(String atomId) => _atomById[atomId];

  @override
  List<AtomEdge> outgoingEdgesOf(String atomId) =>
      List<AtomEdge>.unmodifiable(_outgoingEdgesByAtomId[atomId] ?? const []);

  @override
  List<IdeaAtom> strongestNeighbors(String atomId, {int limit = 2}) {
    if (limit <= 0) return const [];
    final neighbors = _neighborsByAtomId[atomId] ?? const [];
    return List<IdeaAtom>.unmodifiable(
      neighbors.take(limit).map((entry) => _atomById[entry.atomId]!),
    );
  }

  @override
  Set<String> visibleRelationPairs(Set<String> visibleAtomIds) {
    final result = <String>{};
    for (final atomId in visibleAtomIds) {
      final neighbors =
          _neighborsByAtomId[atomId] ?? const <_WeightedNeighbor>[];
      for (final neighbor in neighbors) {
        if (visibleAtomIds.contains(neighbor.atomId)) {
          result.add(_pairKey(atomId, neighbor.atomId));
        }
      }
    }
    return Set<String>.unmodifiable(result);
  }

  @override
  AtomEdge? edgeBetween(String atomId1, String atomId2) =>
      _edgeByPair[_pairKey(atomId1, atomId2)];

  @override
  Discovery? findExactDiscovery(String atomId1, String atomId2) =>
      _discoveryByPair[_pairKey(atomId1, atomId2)];

  @override
  Discovery? findDiscovery(String atomId1, String atomId2) {
    final pairKey = _pairKey(atomId1, atomId2);
    final exact = _discoveryByPair[pairKey];
    if (exact != null) return exact;

    if (_synthesizedDiscoveryByPair.containsKey(pairKey)) {
      return _synthesizedDiscoveryByPair[pairKey];
    }

    final first = _atomById[atomId1];
    final second = _atomById[atomId2];
    if (first == null || second == null) return null;

    final resolved = grammarResolver.resolve(
      first: first,
      second: second,
      connectingEdge: _edgeByPair[pairKey],
      sourcePackId: _activePack?.id,
    );
    _synthesizedDiscoveryByPair[pairKey] = resolved;
    return resolved;
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}

class _WeightedNeighbor {
  const _WeightedNeighbor(this.atomId, this.weight);

  final String atomId;
  final double weight;
}
