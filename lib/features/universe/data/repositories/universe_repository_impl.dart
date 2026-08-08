import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/debug/startup_profile_probe.dart';
import '../../domain/entities/atom_edge.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/universe_repository.dart';

typedef PackStringLoader = Future<String> Function(String assetPath);

class UniverseRepositoryImpl implements UniverseRepository {
  UniverseRepositoryImpl({PackStringLoader? loadString})
    : _loadString = loadString ?? rootBundle.loadString;

  final PackStringLoader _loadString;

  UniversePack? _cachedPack;
  final Map<String, IdeaAtom> _atomById = {};
  final Map<String, List<AtomEdge>> _outgoingEdgesByAtomId = {};
  final Map<String, List<_WeightedNeighbor>> _neighborsByAtomId = {};
  final Map<String, Discovery> _discoveryByPair = {};

  @override
  Future<UniversePack> loadPack(String assetPath) async {
    if (_cachedPack != null) return _cachedPack!;

    final String jsonString;
    try {
      jsonString = await _loadString(assetPath);
      StartupProfileProbe.mark('pack_read');
    } catch (error) {
      throw AppFailure(
        AppFailureCode.packRead,
        'The bundled universe pack could not be read.',
        cause: error,
      );
    }

    try {
      final decoded = json.decode(jsonString);
      StartupProfileProbe.mark('pack_decoded');
      if (decoded is! Map<String, dynamic>) {
        _invalid('Pack root must be a JSON object.');
      }
      final pack = _parseAndValidate(decoded);
      StartupProfileProbe.mark('pack_validated');
      _buildIndexes(pack);
      StartupProfileProbe.mark('graph_indexes_ready');
      _cachedPack = pack;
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

  UniversePack _parseAndValidate(Map<String, dynamic> data) {
    final rawAtoms = _list(data, 'atoms');
    final rawEdges = _list(data, 'edges');
    final rawDiscoveries = _list(data, 'discoveries');

    final atomIds = <String>{};
    final atoms = <IdeaAtom>[];
    for (final raw in rawAtoms) {
      final atom = _map(raw, 'atom');
      final id = _string(atom, 'id');
      if (!atomIds.add(id)) _invalid('Duplicate atom ID: $id');
      final novelty = _score(atom, 'novelty');
      atoms.add(
        IdeaAtom(
          id: id,
          label: _nonEmpty(atom, 'label'),
          summary: _nonEmpty(atom, 'summary'),
          category: _enumByName(IdeaCategory.values, atom, 'category'),
          sourceName: _nonEmpty(atom, 'sourceName'),
          sourceUrl: atom['sourceUrl'] as String?,
          tags: _strings(atom, 'tags'),
          relatedAtomIds: _strings(atom, 'relatedAtomIds'),
          rarity: _enumByName(AtomRarity.values, atom, 'rarity'),
          novelty: novelty,
        ),
      );
    }

    for (final atom in atoms) {
      for (final relatedId in atom.relatedAtomIds) {
        if (!atomIds.contains(relatedId)) {
          _invalid(
            'Atom ${atom.id} references missing related atom $relatedId.',
          );
        }
      }
    }

    final relationPairs = <String>{};
    final edges = <AtomEdge>[];
    for (final raw in rawEdges) {
      final edge = _map(raw, 'edge');
      final source = _string(edge, 'sourceAtomId');
      final target = _string(edge, 'targetAtomId');
      if (!atomIds.contains(source) || !atomIds.contains(target)) {
        _invalid('Edge $source -> $target references a missing atom.');
      }
      if (source == target) _invalid('Self edge is not allowed: $source.');
      final pair = _pairKey(source, target);
      if (!relationPairs.add(pair)) {
        _invalid('Duplicate normalized relation: $pair.');
      }
      edges.add(
        AtomEdge(
          sourceAtomId: source,
          targetAtomId: target,
          type: _enumByName(AtomRelationType.values, edge, 'type'),
          directionality: _enumByName(
            EdgeDirectionality.values,
            edge,
            'directionality',
          ),
          weight: _score(edge, 'weight'),
        ),
      );
    }

    final discoveryIds = <String>{};
    final discoveryPairs = <String>{};
    final discoveries = <Discovery>[];
    for (final raw in rawDiscoveries) {
      final discovery = _map(raw, 'discovery');
      final id = _string(discovery, 'id');
      if (!discoveryIds.add(id)) _invalid('Duplicate discovery ID: $id.');
      final ids = _strings(discovery, 'atomIds');
      if (ids.length != 2 || ids.any((atomId) => !atomIds.contains(atomId))) {
        _invalid('Discovery $id must reference exactly two valid atoms.');
      }
      final pair = _pairKey(ids[0], ids[1]);
      if (!discoveryPairs.add(pair)) {
        _invalid('Duplicate discovery pair: $pair.');
      }
      discoveries.add(
        Discovery(
          id: id,
          atomIds: ids,
          title: _nonEmpty(discovery, 'title'),
          pitch: _nonEmpty(discovery, 'pitch'),
          whyItWorks: _nonEmpty(discovery, 'whyItWorks'),
          tags: _strings(discovery, 'tags'),
          possibleForms: _strings(discovery, 'possibleForms'),
          noveltyScore: _score(discovery, 'noveltyScore'),
          feasibilityScore: _score(discovery, 'feasibilityScore'),
        ),
      );
    }

    return UniversePack(
      id: _nonEmpty(data, 'id'),
      name: _nonEmpty(data, 'name'),
      description: _nonEmpty(data, 'description'),
      version: _nonEmpty(data, 'version'),
      atoms: List.unmodifiable(atoms),
      edges: List.unmodifiable(edges),
      discoveries: List.unmodifiable(discoveries),
    );
  }

  void _buildIndexes(UniversePack pack) {
    _atomById
      ..clear()
      ..addEntries(pack.atoms.map((atom) => MapEntry(atom.id, atom)));
    _outgoingEdgesByAtomId.clear();
    _neighborsByAtomId.clear();
    _discoveryByPair.clear();

    for (final edge in pack.edges) {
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
      List.unmodifiable(_outgoingEdgesByAtomId[atomId] ?? const []);

  @override
  List<IdeaAtom> strongestNeighbors(String atomId, {int limit = 2}) {
    if (limit <= 0) return const [];
    final neighbors = _neighborsByAtomId[atomId] ?? const [];
    return List.unmodifiable(
      neighbors.take(limit).map((entry) => _atomById[entry.atomId]!),
    );
  }

  @override
  Set<String> visibleRelationPairs(Set<String> visibleAtomIds) {
    final result = <String>{};
    for (final atomId in visibleAtomIds) {
      for (final neighbor in _neighborsByAtomId[atomId] ?? const []) {
        if (visibleAtomIds.contains(neighbor.atomId)) {
          result.add(_pairKey(atomId, neighbor.atomId));
        }
      }
    }
    return Set.unmodifiable(result);
  }

  @override
  Discovery? findDiscovery(String atomId1, String atomId2) =>
      _discoveryByPair[_pairKey(atomId1, atomId2)];

  Never _invalid(String message) =>
      throw AppFailure(AppFailureCode.invalidPack, message);

  List<dynamic> _list(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! List) _invalid('$key must be a list.');
    return value;
  }

  Map<String, dynamic> _map(dynamic value, String name) {
    if (value is! Map<String, dynamic>) _invalid('$name must be an object.');
    return value;
  }

  String _string(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) _invalid('$key must be a string.');
    return value;
  }

  String _nonEmpty(Map<String, dynamic> map, String key) {
    final value = _string(map, key);
    if (value.trim().isEmpty) _invalid('$key must not be empty.');
    return value;
  }

  List<String> _strings(Map<String, dynamic> map, String key) {
    final value = _list(map, key);
    if (value.any((item) => item is! String)) {
      _invalid('$key must contain only strings.');
    }
    return List<String>.from(value);
  }

  double _score(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! num) _invalid('$key must be numeric.');
    final score = value.toDouble();
    if (!score.isFinite || score < 0 || score > 1) {
      _invalid('$key must be between 0 and 1.');
    }
    return score;
  }

  T _enumByName<T extends Enum>(
    List<T> values,
    Map<String, dynamic> map,
    String key,
  ) {
    final name = _string(map, key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    _invalid('Invalid $key: $name.');
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}

class _WeightedNeighbor {
  const _WeightedNeighbor(this.atomId, this.weight);

  final String atomId;
  final double weight;
}
