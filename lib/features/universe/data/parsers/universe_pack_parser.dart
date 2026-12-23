import '../../domain/entities/atom_edge.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/discovery_lineage.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import 'json_validation_helpers.dart';

class UniversePackParser {
  const UniversePackParser();

  static const int maxSupportedSchemaVersion = 2;

  UniversePack parse(Object? decoded) {
    final data = JsonValidation.requireMap(decoded, 'pack root');
    final schemaVersion = data.containsKey('schemaVersion')
        ? JsonValidation.requireIntInRange(
            data,
            'schemaVersion',
            1,
            maxSupportedSchemaVersion,
          )
        : 1;
    final packId = JsonValidation.requireNonEmpty(data, 'id');
    final kind = data.containsKey('kind')
        ? JsonValidation.requireEnum(PackKind.values, data, 'kind')
        : PackKind.core;
    final publishedAt = JsonValidation.optionalDateTime(data, 'publishedAt');

    final rawAtoms = JsonValidation.requireList(data, 'atoms');
    final rawEdges = JsonValidation.requireList(data, 'edges');
    final rawDiscoveries = JsonValidation.requireList(data, 'discoveries');

    final atomIds = <String>{};
    final atoms = <IdeaAtom>[];
    for (final raw in rawAtoms) {
      final atom = JsonValidation.requireMap(raw, 'atom');
      final id = JsonValidation.requireNonEmpty(atom, 'id');
      if (!atomIds.add(id)) JsonValidation.invalid('Duplicate atom ID: $id');
      final novelty = JsonValidation.requireScore(atom, 'novelty');
      atoms.add(
        IdeaAtom(
          id: id,
          label: JsonValidation.requireNonEmpty(atom, 'label'),
          summary: JsonValidation.requireNonEmpty(atom, 'summary'),
          labelKo: JsonValidation.optionalString(atom, 'labelKo'),
          summaryKo: JsonValidation.optionalString(atom, 'summaryKo'),
          category: JsonValidation.requireEnum(
            IdeaCategory.values,
            atom,
            'category',
          ),
          sourceName: JsonValidation.requireNonEmpty(atom, 'sourceName'),
          sourceUrl: JsonValidation.optionalString(atom, 'sourceUrl'),
          tags: List<String>.unmodifiable(
            JsonValidation.requireStringList(atom, 'tags'),
          ),
          relatedAtomIds: List<String>.unmodifiable(
            JsonValidation.requireStringList(atom, 'relatedAtomIds'),
          ),
          rarity: JsonValidation.requireEnum(AtomRarity.values, atom, 'rarity'),
          novelty: novelty,
        ),
      );
    }

    for (final atom in atoms) {
      for (final relatedId in atom.relatedAtomIds) {
        if (!atomIds.contains(relatedId)) {
          JsonValidation.invalid(
            'Atom ${atom.id} references missing related atom $relatedId.',
          );
        }
      }
    }

    final relationPairs = <String>{};
    final edges = <AtomEdge>[];
    for (final raw in rawEdges) {
      final edge = JsonValidation.requireMap(raw, 'edge');
      final source = JsonValidation.requireNonEmpty(edge, 'sourceAtomId');
      final target = JsonValidation.requireNonEmpty(edge, 'targetAtomId');
      if (!atomIds.contains(source) || !atomIds.contains(target)) {
        JsonValidation.invalid(
          'Edge $source -> $target references a missing atom.',
        );
      }
      if (source == target) {
        JsonValidation.invalid('Self edge is not allowed: $source.');
      }
      final pair = _pairKey(source, target);
      if (!relationPairs.add(pair)) {
        JsonValidation.invalid('Duplicate normalized relation: $pair.');
      }
      edges.add(
        AtomEdge(
          sourceAtomId: source,
          targetAtomId: target,
          type: JsonValidation.requireEnum(
            AtomRelationType.values,
            edge,
            'type',
          ),
          directionality: JsonValidation.requireEnum(
            EdgeDirectionality.values,
            edge,
            'directionality',
          ),
          weight: JsonValidation.requireScore(edge, 'weight'),
        ),
      );
    }

    final discoveryIds = <String>{};
    final discoveryPairs = <String>{};
    final discoveries = <Discovery>[];
    for (final raw in rawDiscoveries) {
      final discovery = JsonValidation.requireMap(raw, 'discovery');
      final id = JsonValidation.requireNonEmpty(discovery, 'id');
      if (!discoveryIds.add(id)) {
        JsonValidation.invalid('Duplicate discovery ID: $id.');
      }
      final ids = JsonValidation.requireStringList(discovery, 'atomIds');
      if (ids.length != 2 ||
          ids[0] == ids[1] ||
          ids.any((atomId) => !atomIds.contains(atomId))) {
        JsonValidation.invalid(
          'Discovery $id must reference two distinct valid atoms.',
        );
      }
      final pair = _pairKey(ids[0], ids[1]);
      if (!discoveryPairs.add(pair)) {
        JsonValidation.invalid('Duplicate discovery pair: $pair.');
      }
      final originType = discovery.containsKey('originType')
          ? JsonValidation.requireEnum(
              DiscoveryOriginType.values,
              discovery,
              'originType',
            )
          : DiscoveryOriginType.curated;
      final mutations = discovery.containsKey('mutations')
          ? _parseMutations(discovery['mutations'], id)
          : const <DiscoveryMutation>[];
      final possibleFormsKo = discovery['possibleFormsKo'] is List
          ? List<String>.unmodifiable(
              (discovery['possibleFormsKo'] as List)
                  .whereType<String>()
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty),
            )
          : const <String>[];
      discoveries.add(
        Discovery(
          id: id,
          atomIds: List<String>.unmodifiable(ids),
          title: JsonValidation.requireNonEmpty(discovery, 'title'),
          pitch: JsonValidation.requireNonEmpty(discovery, 'pitch'),
          whyItWorks: JsonValidation.requireNonEmpty(discovery, 'whyItWorks'),
          titleKo: JsonValidation.optionalString(discovery, 'titleKo'),
          pitchKo: JsonValidation.optionalString(discovery, 'pitchKo'),
          whyItWorksKo: JsonValidation.optionalString(
            discovery,
            'whyItWorksKo',
          ),
          possibleFormsKo: possibleFormsKo,
          tags: List<String>.unmodifiable(
            JsonValidation.requireStringList(discovery, 'tags'),
          ),
          possibleForms: List<String>.unmodifiable(
            JsonValidation.requireStringList(discovery, 'possibleForms'),
          ),
          noveltyScore: JsonValidation.requireScore(discovery, 'noveltyScore'),
          feasibilityScore: JsonValidation.requireScore(
            discovery,
            'feasibilityScore',
          ),
          originType: originType,
          lineage: DiscoveryLineage(
            originType: originType,
            sourcePackId: packId,
            ancestorAtomIds: List<String>.unmodifiable(ids),
          ),
          mutations: List<DiscoveryMutation>.unmodifiable(mutations),
        ),
      );
    }

    return UniversePack(
      id: packId,
      name: JsonValidation.requireNonEmpty(data, 'name'),
      description: JsonValidation.requireNonEmpty(data, 'description'),
      version: JsonValidation.requireNonEmpty(data, 'version'),
      schemaVersion: schemaVersion,
      kind: kind,
      publishedAt: publishedAt,
      atoms: List<IdeaAtom>.unmodifiable(atoms),
      edges: List<AtomEdge>.unmodifiable(edges),
      discoveries: List<Discovery>.unmodifiable(discoveries),
    );
  }

  List<DiscoveryMutation> _parseMutations(Object? rawList, String discoveryId) {
    if (rawList is! List) {
      JsonValidation.invalid(
        'Discovery $discoveryId mutations must be a list.',
      );
    }
    final seenAxes = <MutationAxis>{};
    final result = <DiscoveryMutation>[];
    for (final raw in rawList) {
      final item = JsonValidation.requireMap(raw, 'mutation');
      final axis = JsonValidation.requireEnum(
        MutationAxis.values,
        item,
        'axis',
      );
      if (!seenAxes.add(axis)) {
        JsonValidation.invalid(
          'Discovery $discoveryId has duplicate mutation axis ${axis.name}.',
        );
      }
      result.add(
        DiscoveryMutation(
          axis: axis,
          label: JsonValidation.requireNonEmpty(item, 'label'),
          title: JsonValidation.requireNonEmpty(item, 'title'),
          pitch: JsonValidation.requireNonEmpty(item, 'pitch'),
          whyItWorks: JsonValidation.requireNonEmpty(item, 'whyItWorks'),
          possibleForms: List<String>.unmodifiable(
            JsonValidation.requireStringList(item, 'possibleForms'),
          ),
          tags: List<String>.unmodifiable(
            JsonValidation.requireStringList(item, 'tags'),
          ),
        ),
      );
    }
    return result;
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}
