import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/config/live_universe_config.dart';
import '../../../../core/providers/database_provider.dart';
import '../../data/datasources/remote_collision_synthesizer.dart';
import '../../data/datasources/remote_deep_branch_expander.dart';
import '../../data/datasources/remote_pack_sync_datasource.dart';
import '../../data/repositories/local_pack_cache_store.dart';
import '../../data/repositories/universe_repository_impl.dart';
import '../../data/repositories/universe_sync_service.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/repositories/deep_branch_expander.dart';
import '../../domain/repositories/universe_repository.dart';
import '../../domain/services/collision_grammar_resolver.dart';
import '../../domain/services/taste_profile_tracker.dart';

final liveUniverseConfigProvider = Provider<LiveUniverseConfig>((ref) {
  return const LiveUniverseConfig();
});

final universeRepositoryProvider = Provider<UniverseRepository>((ref) {
  return UniverseRepositoryImpl();
});

class TasteRevisionController extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final tasteRevisionProvider = NotifierProvider<TasteRevisionController, int>(
  TasteRevisionController.new,
);

class ActiveMoodController extends Notifier<SkyMood> {
  @override
  SkyMood build() => SkyMood.open;

  void selectMood(SkyMood mood) {
    state = mood;
  }
}

final activeMoodProvider = NotifierProvider<ActiveMoodController, SkyMood>(
  ActiveMoodController.new,
);

final tasteTrackerProvider = Provider<UserTasteTracker>((ref) {
  return UserTasteTracker(
    onChanged: (_) {
      try {
        ref.read(tasteRevisionProvider.notifier).bump();
      } catch (_) {
        // Safe when container is disposing.
      }
    },
  );
});

final localPackCacheStoreProvider = Provider<LocalPackCacheStore>((ref) {
  return LocalPackCacheStore(ref.watch(databaseProvider));
});

final remotePackSyncDataSourceProvider = Provider<RemotePackSyncDataSource>((
  ref,
) {
  return RemotePackSyncDataSource(
    config: ref.watch(liveUniverseConfigProvider),
  );
});

final deepBranchExpanderProvider = Provider<DeepBranchExpander>((ref) {
  return RemoteDeepBranchExpander(
    config: ref.watch(liveUniverseConfigProvider),
  );
});

final collisionSynthesizerProvider = Provider<RemoteCollisionSynthesizer>((
  ref,
) {
  return RemoteCollisionSynthesizer(
    config: ref.watch(liveUniverseConfigProvider),
  );
});

final universeSyncServiceProvider = Provider<UniverseSyncService>((ref) {
  return UniverseSyncService(
    repository: ref.watch(universeRepositoryProvider),
    cacheStore: ref.watch(localPackCacheStoreProvider),
    remoteDataSource: ref.watch(remotePackSyncDataSourceProvider),
  );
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

class ActiveEventIdsController extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void setEvents(Set<String> eventIds) {
    state = Set<String>.unmodifiable(eventIds);
  }

  void toggleEvent(String eventId) {
    final next = Set<String>.from(state);
    if (!next.add(eventId)) {
      next.remove(eventId);
    }
    state = Set<String>.unmodifiable(next);
  }
}

final activeEventIdsProvider =
    NotifierProvider<ActiveEventIdsController, Set<String>>(
      ActiveEventIdsController.new,
    );

class DismissedEventIdsController extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void setDismissed(Set<String> eventIds) {
    state = Set<String>.unmodifiable(eventIds);
  }

  void markDismissed(String eventId) {
    state = Set<String>.unmodifiable({...state, eventId});
  }

  void clearDismissed(String eventId) {
    final next = Set<String>.from(state)..remove(eventId);
    state = Set<String>.unmodifiable(next);
  }
}

final dismissedEventIdsProvider =
    NotifierProvider<DismissedEventIdsController, Set<String>>(
      DismissedEventIdsController.new,
    );

class SyncStatusController extends Notifier<SyncReport?> {
  @override
  SyncReport? build() => null;

  void setReport(SyncReport report) {
    state = report;
  }
}

final syncStatusProvider = NotifierProvider<SyncStatusController, SyncReport?>(
  SyncStatusController.new,
);

/// Gentle two-beat onboarding state for first-time visitors to the Sky.
enum SkyOnboardingStage { hidden, tapCloud, dragToCollide, completed }

class SkyOnboardingController extends Notifier<SkyOnboardingStage> {
  @override
  SkyOnboardingStage build() => SkyOnboardingStage.hidden;

  void startIfNeeded({required bool alreadyCompleted}) {
    if (alreadyCompleted) {
      state = SkyOnboardingStage.completed;
      return;
    }
    if (state == SkyOnboardingStage.hidden) {
      state = SkyOnboardingStage.tapCloud;
    }
  }

  void replay() {
    state = SkyOnboardingStage.tapCloud;
  }

  void onCloudTapped() {
    if (state == SkyOnboardingStage.tapCloud) {
      state = SkyOnboardingStage.dragToCollide;
    }
  }

  void complete() {
    state = SkyOnboardingStage.completed;
  }
}

final skyOnboardingProvider =
    NotifierProvider<SkyOnboardingController, SkyOnboardingStage>(
      SkyOnboardingController.new,
    );

final packManifestProvider = FutureProvider<PackManifest>((ref) {
  final repo = ref.watch(universeRepositoryProvider);
  return repo.loadManifest();
});

final universePackProvider = FutureProvider<UniversePack>((ref) async {
  final repo = ref.watch(universeRepositoryProvider);
  final syncService = ref.watch(universeSyncServiceProvider);
  final selectedPackId = ref.watch(activePackIdProvider);
  final activeEventIds = ref.watch(activeEventIdsProvider);

  final base = selectedPackId != null
      ? await repo.loadPackById(selectedPackId)
      : await repo.loadDefaultPack();

  if (activeEventIds.isEmpty) {
    return repo.applyDeltaPacks(const []);
  }

  final manifest = await repo.loadManifest();
  final deltaPackIds = <String>{};
  for (final eventId in activeEventIds) {
    final event = manifest.eventById(eventId);
    if (event != null) {
      deltaPackIds.add(event.packId);
    }
  }
  if (deltaPackIds.isEmpty) {
    return repo.applyDeltaPacks(const []);
  }
  return await syncService.applyActiveDeltaPackIds(deltaPackIds) ?? base;
});

class UniverseSessionState {
  UniverseSessionState({
    required this.visibleAtomIds,
    this.selectedAtomId,
    this.currentDiscovery,
    required this.activeTheme,
    required this.sessionSeed,
    this.synthesisClouds = const {},
    this.recencyOrder = const [],
    this.keptAtomIds = const {},
    this.maxVisibleClouds = 20,
  });

  static const String synthesisPrefix = 'synth::';

  final Set<String> visibleAtomIds;
  final String? selectedAtomId;
  final Discovery? currentDiscovery;
  final UniverseThemeData activeTheme;
  final int sessionSeed;
  final Map<String, Discovery> synthesisClouds;
  final List<String> recencyOrder;
  final Set<String> keptAtomIds;
  final int maxVisibleClouds;

  static String synthesisCloudId(String discoveryId) =>
      '$synthesisPrefix$discoveryId';

  static bool isSynthesisCloudId(String id) => id.startsWith(synthesisPrefix);

  UniverseSessionState copyWith({
    Set<String>? visibleAtomIds,
    String? selectedAtomId,
    Discovery? currentDiscovery,
    UniverseThemeData? activeTheme,
    int? sessionSeed,
    Map<String, Discovery>? synthesisClouds,
    List<String>? recencyOrder,
    Set<String>? keptAtomIds,
    int? maxVisibleClouds,
  }) {
    return UniverseSessionState(
      visibleAtomIds: visibleAtomIds ?? this.visibleAtomIds,
      selectedAtomId: selectedAtomId ?? this.selectedAtomId,
      currentDiscovery: currentDiscovery ?? this.currentDiscovery,
      activeTheme: activeTheme ?? this.activeTheme,
      sessionSeed: sessionSeed ?? this.sessionSeed,
      synthesisClouds: synthesisClouds ?? this.synthesisClouds,
      recencyOrder: recencyOrder ?? this.recencyOrder,
      keptAtomIds: keptAtomIds ?? this.keptAtomIds,
      maxVisibleClouds: maxVisibleClouds ?? this.maxVisibleClouds,
    );
  }
}

class UniverseSessionController extends Notifier<UniverseSessionState> {
  static const CollisionGrammarResolver _recursiveResolver =
      CollisionGrammarResolver();

  final Set<String> _inFlightRemoteExpansions = {};

  @override
  UniverseSessionState build() {
    return UniverseSessionState(
      visibleAtomIds: const {},
      activeTheme: UniverseThemeData.sky,
      sessionSeed: 42,
    );
  }

  void setWindowCapacity(int maxClouds) {
    final clamped = maxClouds.clamp(12, 60);
    if (state.maxVisibleClouds == clamped) return;
    state = state.copyWith(maxVisibleClouds: clamped);
  }

  void setKeptAtoms(Set<String> keptAtomIds) {
    state = state.copyWith(keptAtomIds: Set<String>.unmodifiable(keptAtomIds));
  }

  void addVisibleAtoms(Set<String> newIds) {
    final nextVisible = {...state.visibleAtomIds, ...newIds};
    final nextRecency = _touchRecency(state.recencyOrder, newIds);
    state = _applySlidingWindow(
      state.copyWith(visibleAtomIds: nextVisible, recencyOrder: nextRecency),
      protectedIds: newIds,
    );
  }

  void removeVisibleAtom(String id) {
    final atom = ref.read(universeRepositoryProvider).atomById(id);
    if (atom != null) {
      ref.read(tasteTrackerProvider).recordFlick(atom);
    }
    final updatedVisible = Set<String>.from(state.visibleAtomIds)..remove(id);
    final updatedRecency = state.recencyOrder.where((e) => e != id).toList();
    final updatedSynthesis = Map<String, Discovery>.from(state.synthesisClouds)
      ..remove(id);
    state = state.copyWith(
      visibleAtomIds: updatedVisible,
      recencyOrder: updatedRecency,
      synthesisClouds: updatedSynthesis,
    );
  }

  void setVisibleAtoms(Set<String> ids) {
    state = state.copyWith(
      visibleAtomIds: Set<String>.unmodifiable(ids),
      recencyOrder: ids.toList(growable: false),
    );
  }

  Set<String> expandFrom(String atomId, {int limit = 2}) {
    final repository = ref.read(universeRepositoryProvider);
    final taste = ref.read(tasteTrackerProvider);
    final synthesis = state.synthesisClouds[atomId];

    final candidateIds = <String>[];
    IdeaAtom? tappedAtom;
    if (synthesis != null) {
      for (final constituentId in synthesis.atomIds) {
        for (final neighbor in repository.strongestNeighbors(
          constituentId,
          limit: 6,
        )) {
          if (!state.visibleAtomIds.contains(neighbor.id) &&
              !candidateIds.contains(neighbor.id)) {
            candidateIds.add(neighbor.id);
          }
          if (candidateIds.length >= limit) break;
        }
        if (candidateIds.length >= limit) break;
      }
    } else {
      tappedAtom = repository.atomById(atomId);
      if (tappedAtom != null) taste.recordTap(tappedAtom);
      for (final neighbor
          in repository
              .strongestNeighbors(atomId, limit: 1000)
              .where((atom) => !state.visibleAtomIds.contains(atom.id))
              .take(limit)) {
        candidateIds.add(neighbor.id);
      }

      // Deep-branch local 2-hop bridge fallback when direct neighbors are already
      // on screen, so tapping any cloud never dead-ends.
      if (candidateIds.length < limit) {
        final exclude = {...state.visibleAtomIds, ...candidateIds};
        final twoHop = repository.twoHopNeighbors(
          atomId,
          excludeIds: exclude,
          limit: limit - candidateIds.length,
        );
        for (final atom in twoHop) {
          candidateIds.add(atom.id);
        }
      }

      // Stage 2 async remote deep-branch expansion hook (`POST /v1/expand`).
      if (tappedAtom != null &&
          candidateIds.length < limit &&
          ref.read(liveUniverseConfigProvider).isRemoteConfigured) {
        unawaited(
          _requestRemoteBranchExpansion(
            tappedAtom,
            limit: limit - candidateIds.length,
          ),
        );
      }
    }

    final candidates = candidateIds.toSet();
    final nextVisible = {...state.visibleAtomIds, ...candidates};
    final nextRecency = _touchRecency(state.recencyOrder, {
      atomId,
      ...candidates,
    });

    state = _applySlidingWindow(
      state.copyWith(
        selectedAtomId: atomId,
        visibleAtomIds: nextVisible,
        recencyOrder: nextRecency,
      ),
      protectedIds: {atomId, ...candidates},
    );
    return candidates;
  }

  Future<void> _requestRemoteBranchExpansion(
    IdeaAtom sourceAtom, {
    required int limit,
  }) async {
    if (limit <= 0 || !_inFlightRemoteExpansions.add(sourceAtom.id)) return;
    try {
      final repository = ref.read(universeRepositoryProvider);
      final expander = ref.read(deepBranchExpanderProvider);
      final taste = ref.read(tasteTrackerProvider);
      final knownIds =
          repository.activePack?.atoms.map((a) => a.id).toSet() ?? const {};
      final result = await expander.expandBranch(
        sourceAtom: sourceAtom,
        visibleAtomIds: state.visibleAtomIds,
        knownAtomIds: knownIds,
        tasteWeights: taste.categoryWeights,
        limit: limit,
      );
      if (result.isEmpty) return;
      repository.registerDynamicBranch(result);
      final newAtomIds = result.atoms.map((a) => a.id).toSet();
      if (newAtomIds.isNotEmpty) {
        addVisibleAtoms(newAtomIds);
      }
    } catch (_) {
      // Offline or remote timeout degrades silently without disrupting flow.
    } finally {
      _inFlightRemoteExpansions.remove(sourceAtom.id);
    }
  }

  /// Sends a Discovery back into the Sky as a living Synthesis Cloud so it can
  /// recursively collide with other clouds (Blueprint §7.3).
  String sendDiscoveryToSky(Discovery discovery) {
    final cloudId = UniverseSessionState.synthesisCloudId(discovery.id);
    final nextSynthesis = Map<String, Discovery>.from(state.synthesisClouds)
      ..[cloudId] = discovery;
    final nextVisible = {...state.visibleAtomIds, cloudId};
    final nextRecency = _touchRecency(state.recencyOrder, {cloudId});

    final baseNext = UniverseSessionState(
      visibleAtomIds: nextVisible,
      selectedAtomId: cloudId,
      activeTheme: state.activeTheme,
      sessionSeed: state.sessionSeed,
      synthesisClouds: Map<String, Discovery>.unmodifiable(nextSynthesis),
      recencyOrder: nextRecency,
      keptAtomIds: state.keptAtomIds,
      maxVisibleClouds: state.maxVisibleClouds,
    );
    state = _applySlidingWindow(baseNext, protectedIds: {cloudId});
    return cloudId;
  }

  Discovery? resolveCollision(String firstAtomId, String secondAtomId) {
    final repository = ref.read(universeRepositoryProvider);
    final taste = ref.read(tasteTrackerProvider);
    final synthA = state.synthesisClouds[firstAtomId];
    final synthB = state.synthesisClouds[secondAtomId];

    Discovery? discovery;
    if (synthA != null && synthB != null) {
      discovery = _recursiveResolver.resolveTwoDiscoveries(
        first: synthA,
        second: synthB,
        sourcePackId: repository.activePack?.id,
      );
    } else if (synthA != null) {
      final catalyst = repository.atomById(secondAtomId);
      if (catalyst != null) {
        discovery = _recursiveResolver.resolveRecursive(
          discoveryCloud: synthA,
          catalyst: catalyst,
          sourcePackId: repository.activePack?.id,
        );
      }
    } else if (synthB != null) {
      final catalyst = repository.atomById(firstAtomId);
      if (catalyst != null) {
        discovery = _recursiveResolver.resolveRecursive(
          discoveryCloud: synthB,
          catalyst: catalyst,
          sourcePackId: repository.activePack?.id,
        );
      }
    } else {
      discovery = repository.findDiscovery(firstAtomId, secondAtomId);
      final atomA = repository.atomById(firstAtomId);
      final atomB = repository.atomById(secondAtomId);
      if (atomA != null && atomB != null) {
        taste.recordCollision(atomA, atomB);
      }
    }

    if (discovery != null) {
      final nextRecency = _touchRecency(state.recencyOrder, {
        firstAtomId,
        secondAtomId,
      });
      state = state.copyWith(
        currentDiscovery: discovery,
        recencyOrder: nextRecency,
      );
    }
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
      synthesisClouds: state.synthesisClouds,
      recencyOrder: state.recencyOrder,
      keptAtomIds: state.keptAtomIds,
      maxVisibleClouds: state.maxVisibleClouds,
    );
  }

  /// Clears transient session clouds and rotates the seed to gather a fresh Sky.
  void resetSession({int? newSeed}) {
    state = UniverseSessionState(
      visibleAtomIds: const {},
      activeTheme: state.activeTheme,
      sessionSeed: newSeed ?? state.sessionSeed + 1,
      keptAtomIds: state.keptAtomIds,
      maxVisibleClouds: state.maxVisibleClouds,
    );
  }

  List<String> _touchRecency(List<String> current, Iterable<String> touched) {
    final touchedList = touched.toList(growable: false);
    final touchedSet = touchedList.toSet();
    return [...current.where((id) => !touchedSet.contains(id)), ...touchedList];
  }

  UniverseSessionState _applySlidingWindow(
    UniverseSessionState candidate, {
    required Set<String> protectedIds,
  }) {
    if (candidate.visibleAtomIds.length <= candidate.maxVisibleClouds) {
      return candidate;
    }

    final visible = Set<String>.from(candidate.visibleAtomIds);
    final synthesis = Map<String, Discovery>.from(candidate.synthesisClouds);
    final recency = List<String>.from(candidate.recencyOrder);

    final guard = {
      ...protectedIds,
      if (candidate.selectedAtomId != null) candidate.selectedAtomId!,
      ...candidate.keptAtomIds,
    };

    // First evict oldest non-protected standard atoms; if still over cap,
    // allow evicting oldest non-protected synthesis clouds too.
    for (final allowSynthesis in [false, true]) {
      for (final id in List<String>.from(recency)) {
        if (visible.length <= candidate.maxVisibleClouds) break;
        if (guard.contains(id)) continue;
        if (!allowSynthesis && UniverseSessionState.isSynthesisCloudId(id)) {
          continue;
        }
        visible.remove(id);
        recency.remove(id);
        synthesis.remove(id);
      }
    }

    return candidate.copyWith(
      visibleAtomIds: Set<String>.unmodifiable(visible),
      synthesisClouds: Map<String, Discovery>.unmodifiable(synthesis),
      recencyOrder: List<String>.unmodifiable(recency),
    );
  }
}

final universeSessionProvider =
    NotifierProvider<UniverseSessionController, UniverseSessionState>(
      UniverseSessionController.new,
    );
