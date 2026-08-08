import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/universe_theme.dart';
import '../../../../core/debug/startup_profile_probe.dart';
import '../../../discovery/presentation/widgets/discovery_sheet.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/universe_pack.dart';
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
  late final Ticker _ticker;
  late final InteractionProfileProbe _profileProbe;
  Duration _lastElapsed = Duration.zero;
  Duration? _lastDragTimestamp;

  CloudBody? _draggedBody;
  UniversePack? _currentPack;
  bool _discoverySheetOpen = false;
  Timer? _fusionPresentationTimer;

  @override
  void initState() {
    super.initState();
    _simulation = UniverseSimulation(
      screenSize: const Size(400, 800),
      onCollision: _handleCollision,
      onBodyRemoved: _handleBodyRemoved,
    );
    _profileProbe = InteractionProfileProbe(
      bodyCount: () => _simulation.bodies.length,
      spatialMetrics: () => _simulation.spatialMetrics,
    )..attach();
    _ticker = createTicker(_onTick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      StartupProfileProbe.mark('sky_visible');
    });
  }

  void _handleBodyRemoved(String atomId) {
    ref.read(universeSessionProvider.notifier).removeVisibleAtom(atomId);
  }

  void _spawnInitialAtoms(UniversePack pack, Size canvasSize) {
    _currentPack = pack;
    if (_simulation.bodies.isNotEmpty || canvasSize.isEmpty) return;

    final sessionSeed = ref.read(universeSessionProvider).sessionSeed;
    final random = Random(sessionSeed);
    final requestedCount = _initialBodyCount.clamp(1, pack.atoms.length);
    final initialAtoms = (pack.atoms.toList()..shuffle(random)).take(
      requestedCount,
    );
    final initialAtomIds = <String>{};

    final placements = SpatialLayout.poissonLike(
      viewport: canvasSize,
      count: requestedCount,
      seed: sessionSeed,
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
      final atom = repository.atomById(atomId);
      if (atom == null) continue;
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
      _simulation.addBody(
        CloudBody(
          id: atom.id,
          atomId: atom.id,
          label: atom.label,
          position: origin + outward * distance,
          velocity: outward * _simulation.tuning.spawnOutwardSpeed,
          radius: 40 + atom.rarity.index * 3,
          categoryIndex: atom.category.index,
          rarityLevel: atom.rarity.index,
        ),
      );
    }

    for (final body in List<CloudBody>.from(_simulation.bodies)) {
      if (!session.visibleAtomIds.contains(body.atomId)) {
        _simulation.removeBody(body.id);
      }
    }
    _simulation.setVisibleRelationPairs(
      repository.visibleRelationPairs(session.visibleAtomIds),
    );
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
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _showDiscoverySheet(Discovery discovery) async {
    if (_discoverySheetOpen || !mounted) return;
    _discoverySheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
      ),
    );
    _discoverySheetOpen = false;
    if (mounted && ref.read(universeSessionProvider).currentDiscovery != null) {
      ref.read(universeSessionProvider.notifier).clearDiscovery();
    }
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
    _simulation.dispose();
    super.dispose();
  }

  CloudBody? _findBodyAt(Offset position) {
    for (var index = _simulation.bodies.length - 1; index >= 0; index--) {
      final body = _simulation.bodies[index];
      if ((body.position - position).distance <= body.radius + 10) return body;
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
    HapticFeedback.selectionClick();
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
    HapticFeedback.lightImpact();
    ref.read(universeSessionProvider.notifier).expandFrom(body.atomId);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(universeSessionProvider, (previous, next) {
      if (previous?.visibleAtomIds != next.visibleAtomIds ||
          previous?.selectedAtomId != next.selectedAtomId) {
        _synchronizeMembership(next);
      }
      final discovery = next.currentDiscovery;
      if (discovery != null && previous?.currentDiscovery?.id != discovery.id) {
        _fusionPresentationTimer?.cancel();
        _fusionPresentationTimer = Timer(
          _simulation.tuning.fusionDuration,
          () => WidgetsBinding.instance.addPostFrameCallback((_) {
            _showDiscoverySheet(discovery);
          }),
        );
      } else if (discovery == null) {
        _fusionPresentationTimer?.cancel();
      }
    });

    final packAsync = ref.watch(universePackProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _simulation.screenSize = size;
        return packAsync.when(
          loading: () => Stack(
            children: [
              CustomPaint(
                size: size,
                painter: UniversePainter(
                  simulation: _simulation,
                  theme: UniverseThemeData.sky,
                ),
              ),
              const UniverseLoadingShell(),
            ],
          ),
          error: (error, stack) => UniverseErrorState(
            onRetry: () => ref.invalidate(universePackProvider),
          ),
          data: (pack) {
            _spawnInitialAtoms(pack, size);
            return GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              onPanCancel: _onPanCancel,
              onTapUp: _onTapUp,
              child: CustomPaint(
                size: size,
                painter: UniversePainter(
                  simulation: _simulation,
                  theme: UniverseThemeData.sky,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
