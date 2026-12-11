import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../data/repositories/universe_repository_impl.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/universe_repository.dart';

final universeRepositoryProvider = Provider<UniverseRepository>((ref) {
  return UniverseRepositoryImpl();
});

class ActivePackIdController extends Notifier<String?> {
  @override
  String? build() => null;

  void selectPack(String? packId) {
    state = packId;
  }
}

final activePackIdProvider = NotifierProvider<ActivePackIdController, String?>(
  ActivePackIdController.new,
);

final packManifestProvider = FutureProvider<PackManifest>((ref) {
  final repo = ref.watch(universeRepositoryProvider);
  return repo.loadManifest();
});

final universePackProvider = FutureProvider<UniversePack>((ref) {
  final repo = ref.watch(universeRepositoryProvider);
  final selectedPackId = ref.watch(activePackIdProvider);
  if (selectedPackId != null) {
    return repo.loadPackById(selectedPackId);
  }
  return repo.loadDefaultPack();
});

class UniverseSessionState {
  final Set<String> visibleAtomIds;
  final String? selectedAtomId;
  final Discovery? currentDiscovery;
  final UniverseThemeData activeTheme;
  final int sessionSeed;

  UniverseSessionState({
    required this.visibleAtomIds,
    this.selectedAtomId,
    this.currentDiscovery,
    required this.activeTheme,
    required this.sessionSeed,
  });

  UniverseSessionState copyWith({
    Set<String>? visibleAtomIds,
    String? selectedAtomId,
    Discovery? currentDiscovery,
    UniverseThemeData? activeTheme,
    int? sessionSeed,
  }) {
    return UniverseSessionState(
      visibleAtomIds: visibleAtomIds ?? this.visibleAtomIds,
      selectedAtomId: selectedAtomId ?? this.selectedAtomId,
      currentDiscovery: currentDiscovery ?? this.currentDiscovery,
      activeTheme: activeTheme ?? this.activeTheme,
      sessionSeed: sessionSeed ?? this.sessionSeed,
    );
  }
}

class UniverseSessionController extends Notifier<UniverseSessionState> {
  @override
  UniverseSessionState build() {
    return UniverseSessionState(
      visibleAtomIds: {},
      activeTheme: UniverseThemeData.sky,
      sessionSeed: 42,
    );
  }

  void addVisibleAtoms(Set<String> newIds) {
    state = state.copyWith(
      visibleAtomIds: {...state.visibleAtomIds, ...newIds},
    );
  }

  void removeVisibleAtom(String id) {
    final updated = Set<String>.from(state.visibleAtomIds)..remove(id);
    state = state.copyWith(visibleAtomIds: updated);
  }

  void setVisibleAtoms(Set<String> ids) {
    state = state.copyWith(visibleAtomIds: ids);
  }

  Set<String> expandFrom(String atomId, {int limit = 2}) {
    final repository = ref.read(universeRepositoryProvider);
    final candidates = repository
        .strongestNeighbors(atomId, limit: 1000)
        .where((atom) => !state.visibleAtomIds.contains(atom.id))
        .take(limit)
        .map((atom) => atom.id)
        .toSet();
    state = state.copyWith(
      selectedAtomId: atomId,
      visibleAtomIds: {...state.visibleAtomIds, ...candidates},
    );
    return candidates;
  }

  Discovery? resolveCollision(String firstAtomId, String secondAtomId) {
    final discovery = ref
        .read(universeRepositoryProvider)
        .findDiscovery(firstAtomId, secondAtomId);
    if (discovery != null) setCurrentDiscovery(discovery);
    return discovery;
  }

  void setCurrentDiscovery(Discovery discovery) {
    state = state.copyWith(currentDiscovery: discovery);
  }

  void clearDiscovery() {
    state = UniverseSessionState(
      visibleAtomIds: state.visibleAtomIds,
      selectedAtomId: state.selectedAtomId,
      activeTheme: state.activeTheme,
      sessionSeed: state.sessionSeed,
    );
  }
}

final universeSessionProvider =
    NotifierProvider<UniverseSessionController, UniverseSessionState>(
      UniverseSessionController.new,
    );
