import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/database_provider.dart';
import '../../data/repositories/constellation_repository_impl.dart';
import '../../domain/repositories/constellation_repository.dart';
import '../../../universe/domain/entities/discovery.dart';

final constellationRepositoryProvider = Provider<ConstellationRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return ConstellationRepositoryImpl(db);
});

final savedDiscoveriesProvider = FutureProvider<List<Discovery>>((ref) async {
  final repo = ref.watch(constellationRepositoryProvider);
  return await repo.getSavedDiscoveries();
});
