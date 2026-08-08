import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/repositories/universe_repository.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/atom_edge.dart';
import '../../domain/entities/discovery.dart';

class UniverseRepositoryImpl implements UniverseRepository {
  
  UniversePack? _cachedPack;
  final Map<String, Discovery> _discoveryMap = {};

  @override
  Future<UniversePack> loadPack(String assetPath) async {
    if (_cachedPack != null) return _cachedPack!;
    
    final jsonStr = await rootBundle.loadString(assetPath);
    final data = json.decode(jsonStr) as Map<String, dynamic>;

    final atoms = (data['atoms'] as List).map((a) => IdeaAtom(
      id: a['id'],
      label: a['label'],
      summary: a['summary'],
      category: IdeaCategory.values.firstWhere((e) => e.name == a['category']),
      sourceName: a['sourceName'],
      sourceUrl: a['sourceUrl'],
      tags: List<String>.from(a['tags']),
      relatedAtomIds: List<String>.from(a['relatedAtomIds']),
      rarity: AtomRarity.values.firstWhere((e) => e.name == a['rarity']),
      novelty: (a['novelty'] as num).toDouble(),
    )).toList();

    final edges = (data['edges'] as List).map((e) => AtomEdge(
      sourceAtomId: e['sourceAtomId'],
      targetAtomId: e['targetAtomId'],
      type: AtomRelationType.values.firstWhere((t) => t.name == e['type']),
      directionality: EdgeDirectionality.values.firstWhere((d) => d.name == e['directionality']),
      weight: (e['weight'] as num).toDouble(),
    )).toList();

    final discoveries = (data['discoveries'] as List).map((d) => Discovery(
      id: d['id'],
      atomIds: List<String>.from(d['atomIds']),
      title: d['title'],
      pitch: d['pitch'],
      whyItWorks: d['whyItWorks'],
      tags: List<String>.from(d['tags']),
      possibleForms: List<String>.from(d['possibleForms']),
      noveltyScore: (d['noveltyScore'] as num).toDouble(),
      feasibilityScore: (d['feasibilityScore'] as num).toDouble(),
    )).toList();

    _cachedPack = UniversePack(
      id: data['id'],
      name: data['name'],
      description: data['description'],
      version: data['version'],
      atoms: atoms,
      edges: edges,
      discoveries: discoveries,
    );

    // Build O(1) discovery map
    for (final d in discoveries) {
      if (d.atomIds.length >= 2) {
        final id1 = d.atomIds[0];
        final id2 = d.atomIds[1];
        final minId = id1.compareTo(id2) < 0 ? id1 : id2;
        final maxId = id1.compareTo(id2) < 0 ? id2 : id1;
        _discoveryMap['$minId::$maxId'] = d;
      }
    }

    return _cachedPack!;
  }
  
  @override
  Discovery? findDiscovery(String atomId1, String atomId2) {
    if (_cachedPack == null) return null;
    final minId = atomId1.compareTo(atomId2) < 0 ? atomId1 : atomId2;
    final maxId = atomId1.compareTo(atomId2) < 0 ? atomId2 : atomId1;
    return _discoveryMap['$minId::$maxId'];
  }
}
