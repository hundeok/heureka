import '../entities/atom_edge.dart';
import '../entities/discovery.dart';
import '../entities/idea_atom.dart';
import '../entities/pack_manifest.dart';
import '../entities/universe_pack.dart';
import 'deep_branch_expander.dart';

abstract class UniverseRepository {
  static const String defaultManifestPath = 'assets/data/pack_manifest.json';

  Future<PackManifest> loadManifest([
    String manifestPath = defaultManifestPath,
  ]);
  Future<UniversePack> loadDefaultPack([
    String manifestPath = defaultManifestPath,
  ]);
  Future<UniversePack> loadPackById(
    String packId, [
    String manifestPath = defaultManifestPath,
  ]);
  Future<UniversePack> loadPack(String assetPath);
  void registerCachedManifest(PackManifest manifest);
  void registerCachedPack(String packId, UniversePack pack);
  UniversePack applyDeltaPacks(List<UniversePack> deltas);
  UniversePack registerDynamicBranch(BranchExpansionResult branch);
  Set<String> get activeDeltaPackIds;
  void clearCache();
  UniversePack? get activePack;
  IdeaAtom? atomById(String atomId);
  List<AtomEdge> outgoingEdgesOf(String atomId);
  List<IdeaAtom> strongestNeighbors(String atomId, {int limit = 2});
  List<IdeaAtom> twoHopNeighbors(
    String atomId, {
    required Set<String> excludeIds,
    int limit = 2,
  });
  Set<String> visibleRelationPairs(Set<String> visibleAtomIds);
  AtomEdge? edgeBetween(String atomId1, String atomId2);
  Discovery? findExactDiscovery(String atomId1, String atomId2);
  Discovery? findDiscovery(String atomId1, String atomId2);
}
