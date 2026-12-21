import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/debug/startup_profile_probe.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/providers/preferences_provider.dart';
import '../../../constellation/presentation/providers/constellation_provider.dart';
import '../../../discovery/presentation/widgets/discovery_sheet.dart';
import '../../data/repositories/universe_sync_service.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/universe_pack.dart';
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
      final savedTasteJson = await prefs.getTasteSnapshotJson();
      final onboardingDone = await prefs.hasCompletedOnboarding();
      if (mounted) {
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

      if (mounted && (savedPackId != null || savedEventIds.isNotEmpty)) {
        final manifest = await ref.read(packManifestProvider.future);
        if (mounted &&
            savedPackId != null &&
            manifest.entryById(savedPackId) != null) {
          ref.read(activePackIdProvider.notifier).selectPack(savedPackId);
        }
        if (mounted && savedEventIds.isNotEmpty) {
          final validEvents = savedEventIds
              .where((id) => manifest.eventById(id) != null)
              .toSet();
          if (validEvents.isNotEmpty) {
            ref.read(activeEventIdsProvider.notifier).setEvents(validEvents);
          }
        }
      }

      if (syncService.isRemoteConfigured) {
        unawaited(
          syncService.syncNow().then((report) {
            if (!mounted) return;
            ref.read(syncStatusProvider.notifier).setReport(report);
            if (report.outcome == SyncOutcome.synced ||
                report.outcome == SyncOutcome.upToDate) {
              ref.invalidate(packManifestProvider);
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
    final initialAtoms = ref
        .read(tasteTrackerProvider)
        .selectBalanced(pack.atoms, count: requestedCount, seed: sessionSeed);
    final initialAtomIds = <String>{};

    final placements = SpatialLayout.poissonLike(
      viewport: canvasSize,
      count: requestedCount,
      seed: sessionSeed,
      sideMargin: 72,
      topMargin: max(_simulation.safeInsets.top + 36, 150),
      bottomMargin: max(_simulation.safeInsets.bottom + 36, 120),
    );
    var index = 0;
    for (final atom in initialAtoms) {
      final position = placements[index];
      _simulation.addBody(
        CloudBody(
          id: atom.id,
          atomId: atom.id,
          label: atom.label,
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

      if (synthesis != null) {
        _simulation.addBody(
          CloudBody(
            id: atomId,
            atomId: atomId,
            label: synthesis.title,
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
          label: atom.label,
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

    final synthesis = session.synthesisClouds[body.atomId];
    if (synthesis != null) {
      await constellation.saveDiscovery(synthesis);
      ref.invalidate(savedDiscoveriesProvider);
      feedback.saveDiscovery();
      _showQuietBanner('Saved "${synthesis.title}" to Constellation');
      return;
    }

    final atom = ref.read(universeRepositoryProvider).atomById(body.atomId);
    if (atom == null) return;
    final alreadyKept = session.keptAtomIds.contains(atom.id);
    if (alreadyKept) {
      await constellation.deleteAtom(atom.id);
      final updated = Set<String>.from(session.keptAtomIds)..remove(atom.id);
      ref.read(universeSessionProvider.notifier).setKeptAtoms(updated);
      ref.invalidate(savedAtomsProvider);
      feedback.grabCloud();
      _showQuietBanner('Released "${atom.label}" from orbit');
    } else {
      await constellation.saveAtom(atom);
      final updated = {...session.keptAtomIds, atom.id};
      ref.read(universeSessionProvider.notifier).setKeptAtoms(updated);
      ref.invalidate(savedAtomsProvider);
      ref.read(tasteTrackerProvider).recordSaveOrMutate([atom]);
      feedback.keepOrbit();
      _showQuietBanner('Anchored "${atom.label}" in your orbit');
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
  }

  void _onPanEnd(DragEndDetails details) {
    final body = _draggedBody;
    if (body == null) return;
    _simulation.releaseBody(body, details.velocity.pixelsPerSecond);
    _draggedBody = null;
    _lastDragTimestamp = null;
  }

  void _onPanCancel() {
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

  @override
  Widget build(BuildContext context) {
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
        final desiredCapacity = size.width >= 700 ? 40 : 24;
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
