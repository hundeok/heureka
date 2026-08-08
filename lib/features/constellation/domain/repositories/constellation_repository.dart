import '../../../universe/domain/entities/discovery.dart';

abstract class ConstellationRepository {
  Future<void> saveDiscovery(Discovery discovery);
  Future<List<Discovery>> getSavedDiscoveries();
}
