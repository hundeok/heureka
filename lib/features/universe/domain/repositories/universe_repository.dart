import '../entities/universe_pack.dart';
import '../entities/discovery.dart';

abstract class UniverseRepository {
  Future<UniversePack> loadPack(String assetPath);
  Discovery? findDiscovery(String atomId1, String atomId2);
}
