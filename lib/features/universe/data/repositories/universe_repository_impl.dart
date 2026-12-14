import 'dart:convert';

import '../../../../core/debug/startup_profile_probe.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/atom_edge.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/deep_branch_expander.dart';
import '../../domain/repositories/universe_repository.dart';
import '../../domain/services/collision_grammar_resolver.dart';
import '../../domain/services/universe_pack_merger.dart';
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
    this.packMerger = const UniversePackMerger(),
  }) : _dataSource =
           dataSource ?? UniverseAssetDataSource(loadString: loadString);

  final UniverseAssetDataSource _dataSource;
  final PackManifestParser manifestParser;
  final UniversePackParser packParser;
  final CollisionGrammarResolver grammarResolver;
  final UniversePackMerger packMerger;

  final Map<String, PackManifest> _manifestCacheByPath = {};
  final Map<String, Future<PackManifest>> _inFlightManifests = {};
  final Map<String, UniversePack> _packCacheByPath = {};
  final Map<String, UniversePack> _packCacheById = {};
  final Map<String, Future<UniversePack>> _inFlightPacks = {};

  String? _activePackKey;
  UniversePack? _basePack;
  UniversePack? _activePack;
  List<UniversePack> _activeDeltas = const [];
  final List<IdeaAtom> _dynamicAtoms = [];
  final List<AtomEdge> _dynamicEdges = [];
  final List<Discovery> _dynamicDiscoveries = [];

  final Map<String, IdeaAtom> _atomById = {};
  final Map<String, List<AtomEdge>> _outgoingEdgesByAtomId = {};
  final Map<String, List<_WeightedNeighbor>> _neighborsByAtomId = {};
  final Map<String, AtomEdge> _edgeByPair = {};
  final Map<String, Discovery> _discoveryByPair = {};
  final Map<String, Discovery?> _synthesizedDiscoveryByPair = {};

  @override
  UniversePack? get activePack => _activePack;

  @override
  Set<String> get activeDeltaPackIds =>
      Set<String>.unmodifiable(_activeDeltas.map((d) => d.id));

  @override
  void registerCachedManifest(PackManifest manifest) {
    _manifestCacheByPath[UniverseRepository.defaultManifestPath] = manifest;
  }

  @override
  void registerCachedPack(String packId, UniversePack pack) {
    _packCacheById[packId] = pack;
  }

  @override
  void clearCache() {
    _manifestCacheByPath.clear();
    _packCacheByPath.clear();
    _packCacheById.clear();
    _activePackKey = null;
    _basePack = null;
    _activePack = null;
    _activeDeltas = const [];
    _dynamicAtoms.clear();
    _dynamicEdges.clear();
    _dynamicDiscoveries.clear();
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
    return loadPackById(manifest.defaultPackId, manifestPath);
  }

  @override
  Future<UniversePack> loadPackById(
    String packId, [
    String manifestPath = UniverseRepository.defaultManifestPath,
  ]) async {
    final cachedById = _packCacheById[packId];
    if (cachedById != null) {
      _activateBasePack(packId, cachedById);
      return _activePack!;
    }

    final manifest = await loadManifest(manifestPath);
    final entry = manifest.entryById(packId);
    if (entry == null) {
      throw AppFailure(
        AppFailureCode.invalidPack,
        'Pack "$packId" was not found in the manifest.',
      );
    }
    if (entry.assetPath.isEmpty) {
      throw AppFailure(
        AppFailureCode.packRead,
        'Remote pack "$packId" has not been downloaded yet.',
      );
    }
    return loadPack(entry.assetPath);
  }

  @override
  Future<UniversePack> loadPack(String assetPath) {
    final cached = _packCacheByPath[assetPath];
    if (cached != null) {
      _activateBasePack(assetPath, cached);
      return Future<UniversePack>.value(_activePack!);
    }

    final inFlight = _inFlightPacks[assetPath];
    if (inFlight != null) {
      return inFlight.then((pack) {
        _activateBasePack(assetPath, pack);
        return _activePack!;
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
      _packCacheById[pack.id] = pack;
      _activateBasePack(assetPath, pack);
      StartupProfileProbe.mark('graph_indexes_ready');
      return _activePack!;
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

  @override
  UniversePack applyDeltaPacks(List<UniversePack> deltas) {
    final base = _basePack;
    if (base == null) {
      throw const AppFailure(
        AppFailureCode.invalidPack,
        'Cannot apply delta packs before a base universe pack is loaded.',
      );
    }
    _activeDeltas = List<UniversePack>.unmodifiable(deltas);
    _rebuildMergedActivePack();
    return _activePack!;
  }

  @override
  UniversePack registerDynamicBranch(BranchExpansionResult branch) {
    final base = _basePack;
    if (base == null) {
      throw const AppFailure(
        AppFailureCode.invalidPack,
        'Cannot register dynamic branch before a base universe pack is loaded.',
      );
    }
    if (branch.isEmpty) return _activePack!;
    _dynamicAtoms.addAll(branch.atoms);
    _dynamicEdges.addAll(branch.edges);
    _dynamicDiscoveries.addAll(branch.discoveries);
    _rebuildMergedActivePack();
    return _activePack!;
  }

  void _activateBasePack(String key, UniversePack pack) {
    if (_activePackKey == key && identical(_basePack, pack)) return;
    _activePackKey = key;
    _basePack = pack;
    _dynamicAtoms.clear();
    _dynamicEdges.clear();
    _dynamicDiscoveries.clear();
    _rebuildMergedActivePack();
  }

  void _rebuildMergedActivePack() {
    final base = _basePack;
    if (base == null) return;
    final merged = packMerger.merge(
      base: base,
      deltas: _activeDeltas,
      dynamicAtoms: _dynamicAtoms,
      dynamicEdges: _dynamicEdges,
      dynamicDiscoveries: _dynamicDiscoveries,
    );
    _activePack = merged;
    _buildIndexes(merged);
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
  List<IdeaAtom> twoHopNeighbors(
    String atomId, {
    required Set<String> excludeIds,
    int limit = 2,
  }) {
    if (limit <= 0) return const [];
    final firstHop = _neighborsByAtomId[atomId] ?? const <_WeightedNeighbor>[];
    final scores = <String, double>{};
    for (final hop1 in firstHop) {
      final hop2List =
          _neighborsByAtomId[hop1.atomId] ?? const <_WeightedNeighbor>[];
      for (final hop2 in hop2List) {
        if (hop2.atomId == atomId || excludeIds.contains(hop2.atomId)) continue;
        final combined = hop1.weight * hop2.weight;
        final existing = scores[hop2.atomId];
        if (existing == null || combined > existing) {
          scores[hop2.atomId] = combined;
        }
      }
    }
    final ranked = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return List<IdeaAtom>.unmodifiable(
      ranked.take(limit).map((entry) => _atomById[entry.key]!).toList(),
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
