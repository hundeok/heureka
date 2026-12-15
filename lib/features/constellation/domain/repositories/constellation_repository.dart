import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/domain/entities/idea_atom.dart';

abstract class ConstellationRepository {
  Future<void> saveDiscovery(Discovery discovery);
  Future<List<Discovery>> getSavedDiscoveries();
  Future<Discovery?> getDiscoveryById(String discoveryId);
  Future<void> deleteDiscovery(String discoveryId);
  Future<List<DiscoveryLineage>> getLineageChain(String discoveryId);
  Future<List<Discovery>> getLineageFamily(String discoveryId);

  Future<void> saveAtom(IdeaAtom atom);
  Future<List<IdeaAtom>> getSavedAtoms();
  Future<void> deleteAtom(String atomId);
  Future<bool> isAtomSaved(String atomId);
}
