import '../entities/universe_pack.dart';
import '../entities/discovery.dart';
import '../entities/atom_edge.dart';
import '../entities/idea_atom.dart';

abstract class UniverseRepository {
  Future<UniversePack> loadPack(String assetPath);
  IdeaAtom? atomById(String atomId);
  List<AtomEdge> outgoingEdgesOf(String atomId);
  List<IdeaAtom> strongestNeighbors(String atomId, {int limit = 2});
  Set<String> visibleRelationPairs(Set<String> visibleAtomIds);
  Discovery? findDiscovery(String atomId1, String atomId2);
}
