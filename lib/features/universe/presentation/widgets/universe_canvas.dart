import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/debug/startup_profile_probe.dart';
import '../../../../core/l10n/sky_content_l10n.dart';
import '../../../../core/l10n/sky_locale.dart';
import '../../../../core/l10n/sky_strings.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../discovery/presentation/widgets/discovery_sheet.dart';
import '../../data/repositories/universe_sync_service.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/discovery_lineage.dart';
import '../../domain/entities/idea_atom.dart';
import '../../domain/entities/pack_manifest.dart';
import '../../domain/entities/universe_pack.dart';
import '../../domain/services/collision_grammar_resolver.dart';
import '../../domain/services/taste_profile_tracker.dart';
import '../debug/interaction_profile_probe.dart';
import '../painters/universe_painter.dart';
import '../providers/universe_provider.dart';
import '../simulation/cloud_body.dart';
import '../simulation/spatial_grid.dart';
import '../simulation/universe_simulation.dart';
import 'universe_error_state.dart';
import 'universe_loading_shell.dart';

class UniverseCanvas extends ConsumerStatefulWidget {
  const UniverseCanvas({super.key});

  @override
  ConsumerState<UniverseCanvas> createState() => _UniverseCanvasState();
}

class _UniverseCanvasState extends ConsumerState<UniverseCanvas>
    with SingleTickerProviderStateMixin {
  static const _initialBodyCount = int.fromEnvironment(
    'HEUREKA_PROFILE_BODY_COUNT',
    defaultValue: 12,
  );

  late final UniverseSimulation _simulation;
  late final SkyBackdropPainter _backdropPainter;
  late final UniversePainter _painter;
  late final Ticker _ticker;
  late final InteractionProfileProbe _profileProbe;
  Duration _lastElapsed = Duration.zero;
  Duration? _lastDragTimestamp;

  CloudBody? _draggedBody;
  UniversePack? _currentPack;
  String? _spawnedPackSignature;
  int? _spawnedSessionSeed;
  bool _discoverySheetOpen = false;
  int? _configuredWindowCapacity;
  Timer? _fusionPresentationTimer;
  Timer? _prefetchTimer;
  String? _prefetchCandidateKey;

  @override
  void initState() {
    super.initState();
    _simulation = UniverseSimulation(
      screenSize: const Size(400, 800),
      onCollision: _handleCollision,
      onBodyRemoved: _handleBodyRemoved,
    );
    _backdropPainter = SkyBackdropPainter(theme: UniverseThemeData.sky);
    _painter = UniversePainter(
      simulation: _simulation,
      theme: UniverseThemeData.sky,
    );
    _profileProbe = InteractionProfileProbe(
      bodyCount: () => _simulation.bodies.length,
      spatialMetrics: () => _simulation.spatialMetrics,
    )..attach();
    _ticker = createTicker(_onTick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      StartupProfileProbe.mark('sky_visible');
      unawaited(_hydratePreferencesAndKeptAtoms());
    });
  }

  Future<void> _hydratePreferencesAndKeptAtoms() async {
    if (!mounted) return;
    try {
      final syncService = ref.read(universeSyncServiceProvider);
      await syncService.hydrateLocalCache();
      if (mounted) {
        ref.invalidate(packManifestProvider);
      }

      final prefs = ref.read(appPreferencesRepositoryProvider);
      final haptics = await prefs.isHapticsEnabled();
      final sound = await prefs.isSoundEnabled();
      final savedPackId = await prefs.getActivePackId();
      final savedEventIds = await prefs.getActiveEventIds();
      final dismissedEventIds = await prefs.getDismissedEventIds();
      final savedTasteJson = await prefs.getTasteSnapshotJson();
      final onboardingDone = await prefs.hasCompletedOnboarding();
      final savedLocaleCode = await prefs.getLocaleCode();
      if (mounted) {
        ref
            .read(skyLocalePreferenceProvider.notifier)
            .setPreference(
              SkyLocalePreference.fromStorageCode(savedLocaleCode),
            );
        ref
            .read(dismissedEventIdsProvider.notifier)
            .setDismissed(dismissedEventIds);
        ref
            .read(skyOnboardingProvider.notifier)
            .startIfNeeded(alreadyCompleted: onboardingDone);
      }
      final tasteSnapshot = TasteSnapshot.fromJsonString(savedTasteJson);
      if (mounted &&
          (tasteSnapshot.signalCount > 0 ||
              tasteSnapshot.activeMood != SkyMood.open)) {
        ref.read(tasteTrackerProvider).hydrateFrom(tasteSnapshot);
        ref
            .read(activeMoodProvider.notifier)
            .selectMood(tasteSnapshot.activeMood);
        ref.read(tasteRevisionProvider.notifier).bump();
      }
      ref
          .read(feedbackServiceProvider)
          .configure(hapticsEnabled: haptics, soundEnabled: sound);

      if (mounted) {
        final manifest = await ref.read(packManifestProvider.future);
        if (mounted &&
            savedPackId != null &&
            manifest.entryById(savedPackId) != null) {
          ref.read(activePackIdProvider.notifier).selectPack(savedPackId);
        }
        if (mounted) {
          final validEvents = savedEventIds
              .where((id) => manifest.eventById(id) != null)
              .toSet();
          final mergedEvents = _mergeAutoLatestDaily(
            currentActive: validEvents,
            dismissed: dismissedEventIds,
            manifest: manifest,
          );
          if (mergedEvents.isNotEmpty) {
            ref.read(activeEventIdsProvider.notifier).setEvents(mergedEvents);
            if (mergedEvents.length != validEvents.length ||
                !mergedEvents.containsAll(validEvents)) {
              unawaited(
                prefs.setActiveEventIds(mergedEvents).catchError((_) {}),
              );
            }
          }
        }
      }

      if (syncService.isRemoteConfigured) {
        unawaited(
          syncService.syncNow().then((report) async {
            if (!mounted) return;
            ref.read(syncStatusProvider.notifier).setReport(report);
            if (report.outcome == SyncOutcome.synced ||
                report.outcome == SyncOutcome.upToDate) {
              ref.invalidate(packManifestProvider);
              final refreshed = await ref.read(packManifestProvider.future);
              if (!mounted) return;
              final currentActive = ref.read(activeEventIdsProvider);
              final dismissed = ref.read(dismissedEventIdsProvider);
              final nextActive = _mergeAutoLatestDaily(
                currentActive: currentActive,
                dismissed: dismissed,
                manifest: refreshed,
              );
              if (nextActive.length != currentActive.length ||
                  !nextActive.containsAll(currentActive)) {
                ref.read(activeEventIdsProvider.notifier).setEvents(nextActive);
                unawaited(
                  ref
                      .read(appPreferencesRepositoryProvider)
                      .setActiveEventIds(nextActive)
                      .catchError((_) {}),
                );
              }
            }
            if (report.downloadedPackIds.isNotEmpty) {
              ref.invalidate(universePackProvider);
            }
          }),
        );
      }

      final savedAtoms = await ref
          .read(constellationRepositoryProvider)
          .getSavedAtoms();
      if (!mounted) return;
      final keptIds = savedAtoms.map((a) => a.id).toSet();
      ref.read(universeSessionProvider.notifier).setKeptAtoms(keptIds);
      _simulation.setKeptAtoms(keptIds);
    } catch (_) {
      // Non-fatal: startup continues smoothly with defaults if storage is unavailable.
    }
  }

  /// Auto-weaves the newest live Daily Signal into the Sky unless the player
  /// explicitly turned it off, retiring older automatic daily drops cleanly.
  Set<String> _mergeAutoLatestDaily({
    required Set<String> currentActive,
    required Set<String> dismissed,
    required PackManifest manifest,
  }) {
    final latestDaily = manifest.latestDailyEvent;
    if (latestDaily == null || dismissed.contains(latestDaily.id)) {
      return currentActive;
    }
    if (currentActive.contains(latestDaily.id)) {
      return currentActive;
    }
    final next = Set<String>.from(currentActive)..add(latestDaily.id);
    return next;
  }

  void _handleBodyRemoved(String atomId) {
    if (!mounted) return;
    final session = ref.read(universeSessionProvider);
    if (session.visibleAtomIds.contains(atomId)) {
      ref.read(universeSessionProvider.notifier).removeVisibleAtom(atomId);
    }
  }

  void _spawnInitialAtoms(UniversePack pack, Size canvasSize) {
    _currentPack = pack;
    if (canvasSize.isEmpty) return;
    final session = ref.read(universeSessionProvider);
    final activeDeltas =
        ref.read(universeRepositoryProvider).activeDeltaPackIds.toList()
          ..sort();
    final signature = '${pack.id}|${activeDeltas.join(",")}';
    final packOrSeedChanged =
        _spawnedPackSignature != signature ||
        _spawnedSessionSeed != session.sessionSeed;
    if (_simulation.bodies.isNotEmpty && !packOrSeedChanged) return;
    if (packOrSeedChanged) {
      _simulation.clearAllBodies();
    }
    _spawnedPackSignature = signature;
    _spawnedSessionSeed = session.sessionSeed;

    final sessionSeed = session.sessionSeed;
    final requestedCount = _initialBodyCount.clamp(1, pack.atoms.length);
    final tracker = ref.read(tasteTrackerProvider);
    final List<IdeaAtom> initialAtoms;
    if (activeDeltas.isNotEmpty && pack.atoms.length > requestedCount) {
      // Guarantee up to 3 clouds from active World Events / Daily Signals appear
      // immediately in the Sky so toggling any layer is unmistakably felt.
      final deltaTailCount = min(activeDeltas.length * 10, pack.atoms.length);
      final deltaCandidates = pack.atoms.sublist(
        pack.atoms.length - deltaTailCount,
      );
      final featuredDelta = tracker.selectBalanced(
        deltaCandidates,
        count: min(3, min(deltaCandidates.length, requestedCount)),
        seed: sessionSeed ^ 0x5A17,
      );
      final featuredIds = featuredDelta.map((a) => a.id).toSet();
      final remainingPool = pack.atoms
          .where((a) => !featuredIds.contains(a.id))
          .toList(growable: false);
      final baseSelection = tracker.selectBalanced(
        remainingPool,
        count: (requestedCount - featuredDelta.length).clamp(
          0,
          remainingPool.length,
        ),
        seed: sessionSeed,
      );
      initialAtoms = [...featuredDelta, ...baseSelection];
    } else {
      initialAtoms = tracker.selectBalanced(
        pack.atoms,
        count: requestedCount,
        seed: sessionSeed,
      );
    }
    final initialAtomIds = <String>{};

    final placements = SpatialLayout.poissonLike(
      viewport: canvasSize,
      count: requestedCount,
      seed: sessionSeed,
      sideMargin: 72,
      topMargin: max(_simulation.safeInsets.top + 36, 150),
      bottomMargin: max(_simulation.safeInsets.bottom + 36, 120),
    );
    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    var index = 0;
    for (final atom in initialAtoms) {
      final position = placements[index];
      _simulation.addBody(
        CloudBody(
          id: atom.id,
          atomId: atom.id,
          label: contentL10n.atomLabel(atom, lang),
          position: position,
          radius: 40 + atom.rarity.index * 3,
          isKept: session.keptAtomIds.contains(atom.id),
          categoryIndex: atom.category.index,
          rarityLevel: atom.rarity.index,
        ),
      );
      initialAtomIds.add(atom.id);
      index++;
    }
    StartupProfileProbe.mark('bodies_ready');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(universeSessionProvider.notifier)
          .setVisibleAtoms(initialAtomIds);
    });
  }

  void _synchronizeMembership(UniverseSessionState session) {
    final pack = _currentPack;
    if (pack == null) return;
    final repository = ref.read(universeRepositoryProvider);
    final existingIds = _simulation.bodies.map((body) => body.atomId).toSet();

    for (final atomId in session.visibleAtomIds.difference(existingIds)) {
      final synthesis = session.synthesisClouds[atomId];
      final anchorBodies = session.selectedAtomId == null
          ? null
          : _simulation.bodyByAtomId[session.selectedAtomId!];
      final anchor = anchorBodies == null || anchorBodies.isEmpty
          ? null
          : anchorBodies.first;
      final angle = _stableAngle(atomId, session.sessionSeed);
      final origin =
          anchor?.position ??
          Offset(
            _simulation.screenSize.width / 2,
            _simulation.screenSize.height / 2,
          );
      final distance = (anchor?.radius ?? 40) + 80;
      final outward = Offset(cos(angle), sin(angle));

      final lang = ref.read(skyLanguageProvider);
      final contentL10n =
          ref.read(skyContentL10nProvider).asData?.value ??
          SkyContentL10n.empty;

      if (synthesis != null) {
        final localized = contentL10n.localizeDiscovery(synthesis, lang);
        _simulation.addBody(
          CloudBody(
            id: atomId,
            atomId: atomId,
            label: localized.title,
            position: origin + outward * (distance * 0.6),
            velocity: outward * (_simulation.tuning.spawnOutwardSpeed * 0.8),
            radius: 46,
            isSynthesis: true,
            rarityLevel: 2,
          ),
        );
        continue;
      }

      final atom = repository.atomById(atomId);
      if (atom == null) continue;
      _simulation.addBody(
        CloudBody(
          id: atom.id,
          atomId: atom.id,
          label: contentL10n.atomLabel(atom, lang),
          position: origin + outward * distance,
          velocity: outward * _simulation.tuning.spawnOutwardSpeed,
          radius: 40 + atom.rarity.index * 3,
          isKept: session.keptAtomIds.contains(atom.id),
          categoryIndex: atom.category.index,
          rarityLevel: atom.rarity.index,
        ),
      );
    }

    for (final body in List<CloudBody>.from(_simulation.bodies)) {
      if (!session.visibleAtomIds.contains(body.atomId) && !body.isRemoving) {
        _simulation.beginGracefulRemoval(body.id);
      }
    }

    final relationPairs = Set<String>.from(
      repository.visibleRelationPairs(session.visibleAtomIds),
    );
    // Tether live Synthesis Clouds gently to their visible parent atoms.
    for (final entry in session.synthesisClouds.entries) {
      if (!session.visibleAtomIds.contains(entry.key)) continue;
      for (final constituent in entry.value.atomIds) {
        if (session.visibleAtomIds.contains(constituent)) {
          final pair = entry.key.compareTo(constituent) < 0
              ? '${entry.key}::$constituent'
              : '$constituent::${entry.key}';
          relationPairs.add(pair);
        }
      }
    }

    _simulation.setVisibleRelationPairs(relationPairs);
    _simulation.setKeptAtoms(session.keptAtomIds);
    _simulation.setSelectedAtom(session.selectedAtomId);
  }

  double _stableAngle(String atomId, int seed) {
    var hash = seed;
    for (final unit in atomId.codeUnits) {
      hash = 0x1fffffff & (hash * 31 + unit);
    }
    return (hash % 360) * pi / 180;
  }

  void _handleCollision(CollisionEvent event) {
    final discovery = ref
        .read(universeSessionProvider.notifier)
        .resolveCollision(event.bodyA.atomId, event.bodyB.atomId);
    _simulation.markCombinationFeedback(
      event.bodyA,
      event.bodyB,
      successful: discovery != null,
    );
    if (discovery != null) {
      ref.read(feedbackServiceProvider).collisionSpark();
      if (ref.read(skyOnboardingProvider) != SkyOnboardingStage.completed) {
        ref.read(skyOnboardingProvider.notifier).complete();
        unawaited(
          ref
              .read(appPreferencesRepositoryProvider)
              .setOnboardingCompleted(true)
              .catchError((_) {}),
        );
      }
    }
  }

  Future<void> _showDiscoverySheet(Discovery discovery) async {
    if (_discoverySheetOpen || !mounted) return;
    _discoverySheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => DiscoverySheet(
        discovery: discovery,
        onClose: () {
          ref.read(universeSessionProvider.notifier).clearDiscovery();
          Navigator.of(context).pop();
        },
        onSaved: () {
          ref.read(universeSessionProvider.notifier).clearDiscovery();
        },
        onSendToSky: (sent) {
          ref.read(universeSessionProvider.notifier).sendDiscoveryToSky(sent);
        },
      ),
    );
    _discoverySheetOpen = false;
    if (mounted && ref.read(universeSessionProvider).currentDiscovery != null) {
      ref.read(universeSessionProvider.notifier).clearDiscovery();
    }
  }

  Future<void> _handleLongPressStart(LongPressStartDetails details) async {
    final body = _findBodyAt(details.localPosition);
    if (body == null || body.isRemoving) return;

    final session = ref.read(universeSessionProvider);
    final constellation = ref.read(constellationRepositoryProvider);
    final feedback = ref.read(feedbackServiceProvider);

    final strings = ref.read(skyStringsProvider);
    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;

    final synthesis = session.synthesisClouds[body.atomId];
    if (synthesis != null) {
      await constellation.saveDiscovery(synthesis);
      ref.invalidate(savedDiscoveriesProvider);
      feedback.saveDiscovery();
      final localized = contentL10n.localizeDiscovery(synthesis, lang);
      _showQuietBanner(strings.savedSynthesisBanner(localized.title));
      return;
    }

    final atom = ref.read(universeRepositoryProvider).atomById(body.atomId);
    if (atom == null) return;
    final localizedLabel = contentL10n.atomLabel(atom, lang);
    final alreadyKept = session.keptAtomIds.contains(atom.id);
    if (alreadyKept) {
      await constellation.deleteAtom(atom.id);
      final updated = Set<String>.from(session.keptAtomIds)..remove(atom.id);
      ref.read(universeSessionProvider.notifier).setKeptAtoms(updated);
      ref.invalidate(savedAtomsProvider);
      feedback.grabCloud();
      _showQuietBanner(strings.releasedAtomBanner(localizedLabel));
    } else {
      await constellation.saveAtom(atom);
      final updated = {...session.keptAtomIds, atom.id};
      ref.read(universeSessionProvider.notifier).setKeptAtoms(updated);
      ref.invalidate(savedAtomsProvider);
      ref.read(tasteTrackerProvider).recordSaveOrMutate([atom]);
      feedback.keepOrbit();
      _showQuietBanner(strings.anchoredAtomBanner(localizedLabel));
    }
  }

  void _showQuietBanner(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000;
    _lastElapsed = elapsed;
    final stopwatch = InteractionProfileProbe.enabled
        ? (Stopwatch()..start())
        : null;
    _simulation.update(dt);
    if (stopwatch != null) {
      stopwatch.stop();
      _profileProbe.recordSimulation(stopwatch.elapsed);
    }
  }

  @override
  void dispose() {
    _fusionPresentationTimer?.cancel();
    _prefetchTimer?.cancel();
    _profileProbe.detach();
    _ticker.dispose();
    _painter.disposeCaches();
    _simulation.dispose();
    super.dispose();
  }

  CloudBody? _findBodyAt(Offset position) {
    for (var index = _simulation.bodies.length - 1; index >= 0; index--) {
      final body = _simulation.bodies[index];
      final rx = body.visualHalfWidth + 10;
      final ry = body.visualHalfHeight + 10;
      final dx = (position.dx - body.position.dx) / rx;
      final dy = (position.dy - body.position.dy) / ry;
      if (dx * dx + dy * dy <= 1.0) return body;
    }
    return null;
  }

  void _onPanStart(DragStartDetails details) {
    _draggedBody = _findBodyAt(details.localPosition);
    _lastDragTimestamp = details.sourceTimeStamp;
    final body = _draggedBody;
    if (body == null) return;
    body.isDragging = true;
    body.wasRecentlyDragged = true;
    body.recentReleaseTimer = 0;
    body.velocity = Offset.zero;
    ref.read(feedbackServiceProvider).grabCloud();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final body = _draggedBody;
    if (body == null) return;
    final timestamp = details.sourceTimeStamp;
    final elapsedMicros = timestamp == null || _lastDragTimestamp == null
        ? 16667
        : (timestamp - _lastDragTimestamp!).inMicroseconds;
    final dt = max(elapsedMicros / 1000000, 1 / 240);
    _lastDragTimestamp = timestamp;
    _simulation.moveDraggedBody(
      body,
      body.position + details.delta,
      details.delta / dt,
    );
    _maybeScheduleProximityPrefetch(body);
  }

  void _maybeScheduleProximityPrefetch(CloudBody dragged) {
    if (!ref.read(liveUniverseConfigProvider).isRemoteConfigured) return;
    CloudBody? closest;
    var bestDistSq = double.infinity;
    for (final other in _simulation.bodies) {
      if (identical(other, dragged)) continue;
      final threshold = dragged.visualHalfWidth + other.visualHalfWidth + 28;
      final dx = dragged.position.dx - other.position.dx;
      final dy = dragged.position.dy - other.position.dy;
      final distSq = dx * dx + dy * dy;
      if (distSq <= threshold * threshold && distSq < bestDistSq) {
        bestDistSq = distSq;
        closest = other;
      }
    }
    if (closest == null) {
      _prefetchTimer?.cancel();
      _prefetchCandidateKey = null;
      return;
    }
    final a = dragged.atomId;
    final b = closest.atomId;
    final pairKey = a.compareTo(b) < 0 ? '$a::$b' : '$b::$a';
    if (pairKey == _prefetchCandidateKey) return;

    _prefetchTimer?.cancel();
    _prefetchCandidateKey = pairKey;
    _prefetchTimer = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      _prefetchPairIfUncurated(a, b);
    });
  }

  void _prefetchPairIfUncurated(String atomAId, String atomBId) {
    final session = ref.read(universeSessionProvider);
    final repo = ref.read(universeRepositoryProvider);
    final synthA = session.synthesisClouds[atomAId];
    final synthB = session.synthesisClouds[atomBId];
    final Discovery? preview;
    if (synthA != null || synthB != null) {
      final parent = synthA ?? synthB!;
      final otherId = synthA != null ? atomBId : atomAId;
      final otherAtom = repo.atomById(otherId);
      if (otherAtom == null) return;
      preview = const CollisionGrammarResolver().resolveRecursive(
        discoveryCloud: parent,
        catalyst: otherAtom,
      );
    } else {
      preview = repo.findDiscovery(atomAId, atomBId);
    }
    if (preview == null || preview.originType == DiscoveryOriginType.curated) {
      return;
    }
    _prefetchDiscovery(preview);
  }

  void _prefetchDiscovery(Discovery discovery) {
    if (discovery.originType == DiscoveryOriginType.curated) return;
    final synth = ref.read(collisionSynthesizerProvider);
    if (!synth.isEnabled) return;
    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final repo = ref.read(universeRepositoryProvider);
    final labels = discovery.atomIds
        .map(
          (id) => contentL10n.atomLabelById(
            id,
            repo.atomById(id)?.label ?? id.replaceAll('_', ' '),
            lang,
          ),
        )
        .toList(growable: false);
    synth.prefetch(
      discovery: discovery,
      ingredientLabels: labels,
      languageCode: lang.code,
    );
  }

  void _onPanEnd(DragEndDetails details) {
    _prefetchTimer?.cancel();
    _prefetchCandidateKey = null;
    final body = _draggedBody;
    if (body == null) return;
    _simulation.releaseBody(body, details.velocity.pixelsPerSecond);
    _draggedBody = null;
    _lastDragTimestamp = null;
  }

  void _onPanCancel() {
    _prefetchTimer?.cancel();
    _prefetchCandidateKey = null;
    final body = _draggedBody;
    if (body != null) _simulation.releaseBody(body, Offset.zero);
    _draggedBody = null;
    _lastDragTimestamp = null;
  }

  void _onTapUp(TapUpDetails details) {
    final body = _findBodyAt(details.localPosition);
    if (body == null) return;
    ref.read(feedbackServiceProvider).tapCloud();
    ref.read(skyOnboardingProvider.notifier).onCloudTapped();
    ref.read(universeSessionProvider.notifier).expandFrom(body.atomId);
  }

  void _refreshLiveCloudLabels() {
    if (_simulation.bodies.isEmpty) return;
    final lang = ref.read(skyLanguageProvider);
    final contentL10n =
        ref.read(skyContentL10nProvider).asData?.value ?? SkyContentL10n.empty;
    final repository = ref.read(universeRepositoryProvider);
    final session = ref.read(universeSessionProvider);
    _simulation.relabelBodies((body) {
      final synthesis = session.synthesisClouds[body.atomId];
      if (synthesis != null) {
        return contentL10n.localizeDiscovery(synthesis, lang).title;
      }
      final atom = repository.atomById(body.atomId);
      if (atom != null) {
        return contentL10n.atomLabel(atom, lang);
      }
      return body.label;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(skyLanguageProvider, (_, _) => _refreshLiveCloudLabels());
    ref.listen(skyContentL10nProvider, (_, _) => _refreshLiveCloudLabels());
    ref.listen(tasteRevisionProvider, (_, _) {
      final snapshotJson = ref
          .read(tasteTrackerProvider)
          .toSnapshot()
          .toJsonString();
      unawaited(
        ref
            .read(appPreferencesRepositoryProvider)
            .saveTasteSnapshotJson(snapshotJson)
            .catchError((_) {}),
      );
    });

    ref.listen(universeSessionProvider, (previous, next) {
      if (previous?.sessionSeed != next.sessionSeed && _currentPack != null) {
        _spawnInitialAtoms(_currentPack!, _simulation.screenSize);
        return;
      }
      if (previous?.visibleAtomIds != next.visibleAtomIds ||
          previous?.selectedAtomId != next.selectedAtomId ||
          previous?.keptAtomIds != next.keptAtomIds ||
          previous?.synthesisClouds != next.synthesisClouds) {
        _synchronizeMembership(next);
      }
      final discovery = next.currentDiscovery;
      if (discovery != null && previous?.currentDiscovery?.id != discovery.id) {
        _prefetchDiscovery(discovery);
        _fusionPresentationTimer?.cancel();
        _fusionPresentationTimer = Timer(
          _simulation.tuning.fusionDuration,
          () => WidgetsBinding.instance.addPostFrameCallback((_) {
            unawaited(_showDiscoverySheet(discovery));
          }),
        );
      } else if (discovery == null) {
        _fusionPresentationTimer?.cancel();
      }
    });

    final mediaPadding = MediaQuery.paddingOf(context);
    final packAsync = ref.watch(universePackProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _simulation.screenSize = size;
        _simulation.safeInsets = EdgeInsets.fromLTRB(
          mediaPadding.left,
          mediaPadding.top + 76,
          mediaPadding.right,
          mediaPadding.bottom + 76,
        );
        final desiredCapacity = size.width >= 700 ? 36 : 20;
        if (_configuredWindowCapacity != desiredCapacity) {
          _configuredWindowCapacity = desiredCapacity;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref
                .read(universeSessionProvider.notifier)
                .setWindowCapacity(desiredCapacity);
          });
        }
        return packAsync.when(
          loading: () => Stack(
            children: [
              RepaintBoundary(
                child: CustomPaint(size: size, painter: _backdropPainter),
              ),
              const UniverseLoadingShell(),
            ],
          ),
          error: (error, stack) => UniverseErrorState(
            onRetry: () => ref.invalidate(universePackProvider),
          ),
          data: (pack) {
            _spawnInitialAtoms(pack, size);
            return Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(size: size, painter: _backdropPainter),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  onPanCancel: _onPanCancel,
                  onTapUp: _onTapUp,
                  onLongPressStart: (details) =>
                      unawaited(_handleLongPressStart(details)),
                  child: RepaintBoundary(
                    child: CustomPaint(size: size, painter: _painter),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
