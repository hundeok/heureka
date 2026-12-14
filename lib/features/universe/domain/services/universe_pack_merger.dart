import '../entities/atom_edge.dart';
import '../entities/discovery.dart';
import '../entities/idea_atom.dart';
import '../entities/universe_pack.dart';

/// Deterministic, O(N+E) merger that layers Daily Drops, World Event delta
/// packs, and dynamically expanded branches onto a base [UniversePack].
class UniversePackMerger {
  const UniversePackMerger();

  UniversePack merge({
    required UniversePack base,
    List<UniversePack> deltas = const [],
    List<IdeaAtom> dynamicAtoms = const [],
    List<AtomEdge> dynamicEdges = const [],
    List<Discovery> dynamicDiscoveries = const [],
  }) {
    if (deltas.isEmpty &&
        dynamicAtoms.isEmpty &&
        dynamicEdges.isEmpty &&
        dynamicDiscoveries.isEmpty) {
      return base;
    }

    final atomsById = <String, IdeaAtom>{
      for (final atom in base.atoms) atom.id: atom,
    };
    for (final delta in deltas) {
      for (final atom in delta.atoms) {
        atomsById[atom.id] = atom;
      }
    }
    for (final atom in dynamicAtoms) {
      atomsById.putIfAbsent(atom.id, () => atom);
    }

    final edgesByPair = <String, AtomEdge>{};
    void ingestEdges(Iterable<AtomEdge> edges) {
      for (final edge in edges) {
        if (edge.sourceAtomId == edge.targetAtomId) continue;
        if (!atomsById.containsKey(edge.sourceAtomId) ||
            !atomsById.containsKey(edge.targetAtomId)) {
          continue;
        }
        final key = _pairKey(edge.sourceAtomId, edge.targetAtomId);
        final existing = edgesByPair[key];
        if (existing == null || edge.weight >= existing.weight) {
          edgesByPair[key] = edge;
        }
      }
    }

    ingestEdges(base.edges);
    for (final delta in deltas) {
      ingestEdges(delta.edges);
    }
    ingestEdges(dynamicEdges);

    final discoveriesByPair = <String, Discovery>{};
    void ingestDiscoveries(Iterable<Discovery> discoveries) {
      for (final discovery in discoveries) {
        if (discovery.atomIds.length < 2) continue;
        final a = discovery.atomIds[0];
        final b = discovery.atomIds[1];
        if (!atomsById.containsKey(a) || !atomsById.containsKey(b)) continue;
        discoveriesByPair[_pairKey(a, b)] = discovery;
      }
    }

    ingestDiscoveries(base.discoveries);
    for (final delta in deltas) {
      ingestDiscoveries(delta.discoveries);
    }
    ingestDiscoveries(dynamicDiscoveries);

    return base.copyWith(
      atoms: List<IdeaAtom>.unmodifiable(atomsById.values),
      edges: List<AtomEdge>.unmodifiable(edgesByPair.values),
      discoveries: List<Discovery>.unmodifiable(discoveriesByPair.values),
    );
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}
