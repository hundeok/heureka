import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../../universe/domain/entities/discovery_lineage.dart';
import '../../../universe/domain/entities/idea_atom.dart';
import '../../data/repositories/constellation_repository_impl.dart';
import '../../domain/repositories/constellation_repository.dart';

final constellationRepositoryProvider = Provider<ConstellationRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return ConstellationRepositoryImpl(db);
});

final savedDiscoveriesProvider = FutureProvider<List<Discovery>>((ref) {
  final repo = ref.watch(constellationRepositoryProvider);
  return repo.getSavedDiscoveries();
});

final savedAtomsProvider = FutureProvider<List<IdeaAtom>>((ref) {
  final repo = ref.watch(constellationRepositoryProvider);
  return repo.getSavedAtoms();
});

final discoveryLineageProvider = FutureProvider.autoDispose
    .family<List<DiscoveryLineage>, String>((ref, discoveryId) {
      final repo = ref.watch(constellationRepositoryProvider);
      return repo.getLineageChain(discoveryId);
    });

final discoveryFamilyProvider = FutureProvider.autoDispose
    .family<List<Discovery>, String>((ref, discoveryId) {
      final repo = ref.watch(constellationRepositoryProvider);
      return repo.getLineageFamily(discoveryId);
    });
