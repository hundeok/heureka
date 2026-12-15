import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../universe/domain/entities/discovery.dart';
import '../../domain/services/forge_spec_synthesizer.dart';

final forgeSpecSynthesizerProvider = Provider<ForgeSpecSynthesizer>((ref) {
  return const ForgeSpecSynthesizer();
});

final forgeDiscoveryProvider = FutureProvider.autoDispose
    .family<Discovery?, String>((ref, discoveryId) {
      final repo = ref.watch(constellationRepositoryProvider);
      return repo.getDiscoveryById(discoveryId);
    });
