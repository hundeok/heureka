import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

import '../../../../app/theme/universe_theme.dart';
import '../simulation/universe_simulation.dart';
import '../simulation/cloud_body.dart';
import '../painters/universe_painter.dart';
import '../providers/universe_provider.dart';
import '../../domain/entities/discovery.dart';
import '../../domain/entities/universe_pack.dart';
import '../../../discovery/presentation/widgets/discovery_sheet.dart';
import 'universe_loading_shell.dart';
import 'universe_error_state.dart';

class UniverseCanvas extends ConsumerStatefulWidget {
  const UniverseCanvas({super.key});

  @override
  ConsumerState<UniverseCanvas> createState() => _UniverseCanvasState();
}

class _UniverseCanvasState extends ConsumerState<UniverseCanvas> with SingleTickerProviderStateMixin {
  late UniverseSimulation _simulation;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  
  CloudBody? _draggedBody;
  UniversePack? _currentPack;

  @override
  void initState() {
    super.initState();
    _simulation = UniverseSimulation(
      screenSize: const Size(400, 800),
      onCollision: _handleCollision,
      onBodyRemoved: _handleBodyRemoved,
    );
    _ticker = createTicker(_onTick)..start();
  }
  
  void _handleBodyRemoved(String atomId) {
    // Synchronize removal back to the controller
    ref.read(universeSessionProvider.notifier).removeVisibleAtom(atomId);
  }

  void _spawnInitialAtoms(UniversePack pack, Size canvasSize) {
    _currentPack = pack;
    if (_simulation.bodies.isNotEmpty) return;
    if (canvasSize.width == 0 || canvasSize.height == 0) return;
    
    // Seed from controller
    final sessionSeed = ref.read(universeSessionProvider).sessionSeed;
    final random = Random(sessionSeed); 
    final initialAtoms = (pack.atoms.toList()..shuffle(random)).take(12).toList();
    
    final topPadding = 120.0;
    final bottomPadding = 120.0;
    
    final initialAtomIds = <String>{};
    
    for (int i = 0; i < initialAtoms.length; i++) {
      final atom = initialAtoms[i];
      final r = sqrt(i + 0.5) * (canvasSize.width / 4);
      final theta = i * 2.39996;
      
      var cx = canvasSize.width / 2 + r * cos(theta);
      var cy = canvasSize.height / 2 + r * sin(theta);
      
      cx = cx.clamp(50.0, canvasSize.width - 50.0);
      cy = cy.clamp(topPadding, canvasSize.height - bottomPadding);
      
      _simulation.addBody(CloudBody(
        id: atom.id,
        atomId: atom.id,
        label: atom.label,
        position: Offset(cx, cy),
      ));
      initialAtomIds.add(atom.id);
    }
    
    // Notify controller
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(universeSessionProvider.notifier).setVisibleAtoms(initialAtomIds);
    });
  }

  void _handleCollision(CollisionEvent event) {
    HapticFeedback.heavyImpact();
    
    final repo = ref.read(universeRepositoryProvider);
    final discovery = repo.findDiscovery(event.bodyA.atomId, event.bodyB.atomId);
    
    if (discovery != null) {
      ref.read(universeSessionProvider.notifier).setCurrentDiscovery(discovery);
      _showDiscoverySheet(discovery);
    } else {
      final diff = event.bodyA.position - event.bodyB.position;
      final dist = diff.distance;
      if (dist > 0) {
        final push = (diff / dist) * 150.0;
        event.bodyA.velocity += push;
        event.bodyB.velocity -= push;
      }
    }
  }

  void _showDiscoverySheet(Discovery discovery) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DiscoverySheet(
        discovery: discovery,
        onClose: () {
          ref.read(universeSessionProvider.notifier).clearDiscovery();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    
    if (dt < 0.1) {
      // Build active edges graph based on current pack
      final activeEdgesGraph = <String, List<String>>{};
      if (_currentPack != null) {
        final visibleIds = ref.read(universeSessionProvider).visibleAtomIds;
        for (final edge in _currentPack!.edges) {
          if (visibleIds.contains(edge.sourceAtomId) && visibleIds.contains(edge.targetAtomId)) {
            activeEdgesGraph.putIfAbsent(edge.sourceAtomId, () => []).add(edge.targetAtomId);
            if (edge.directionality.name == 'bidirectional') {
              activeEdgesGraph.putIfAbsent(edge.targetAtomId, () => []).add(edge.sourceAtomId);
            }
          }
        }
      }
      _simulation.update(dt, activeEdgesGraph);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _simulation.dispose();
    super.dispose();
  }

  CloudBody? _findBodyAt(Offset position) {
    for (var i = _simulation.bodies.length - 1; i >= 0; i--) {
      final body = _simulation.bodies[i];
      if ((body.position - position).distance <= body.radius + 10) {
        return body;
      }
    }
    return null;
  }

  void _onPanStart(DragStartDetails details) {
    _draggedBody = _findBodyAt(details.localPosition);
    if (_draggedBody != null) {
      _draggedBody!.isDragging = true;
      _draggedBody!.wasRecentlyDragged = true;
      _draggedBody!.recentReleaseTimer = 0.0;
      _draggedBody!.velocity = Offset.zero;
      HapticFeedback.selectionClick();
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_draggedBody != null) {
      _draggedBody!.position += details.delta;
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_draggedBody != null) {
      _draggedBody!.isDragging = false;
      _draggedBody!.recentReleaseTimer = 1.0;
      _draggedBody!.velocity = details.velocity.pixelsPerSecond;
      _draggedBody = null;
    }
  }

  void _onTapUp(TapUpDetails details) {
    final body = _findBodyAt(details.localPosition);
    if (body != null && _currentPack != null) {
      HapticFeedback.selectionClick();
      
      final pack = _currentPack!;
      final visibleIds = ref.read(universeSessionProvider).visibleAtomIds;
      
      final relatedAtomIds = <String>{};
      for (final edge in pack.edges) {
        if (edge.sourceAtomId == body.atomId) {
          relatedAtomIds.add(edge.targetAtomId);
        } else if (edge.targetAtomId == body.atomId && edge.directionality.name == 'bidirectional') {
          relatedAtomIds.add(edge.sourceAtomId);
        }
      }
      
      final candidates = relatedAtomIds.where((id) => !visibleIds.contains(id)).toList();
      if (candidates.isEmpty) return;
      
      final sessionSeed = ref.read(universeSessionProvider).sessionSeed;
      final random = Random(sessionSeed + DateTime.now().millisecondsSinceEpoch);
      candidates.shuffle(random);
      final toAdd = candidates.take(2).toList();
      
      for (final relatedId in toAdd) {
        final relatedAtom = pack.atoms.firstWhere((a) => a.id == relatedId);
        
        final angle = random.nextDouble() * 2 * pi;
        final distance = body.radius + 80.0;
        final pos = body.position + Offset(cos(angle) * distance, sin(angle) * distance);
        
        _simulation.addBody(CloudBody(
          id: relatedAtom.id, 
          atomId: relatedAtom.id,
          label: relatedAtom.label, 
          position: pos,
        ));
      }
      
      ref.read(universeSessionProvider.notifier).addVisibleAtoms(toAdd.toSet());
    }
  }

  @override
  Widget build(BuildContext context) {
    final packAsync = ref.watch(universePackProvider);
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _simulation.screenSize = size;
        
        Widget content = Container(
          decoration: BoxDecoration(gradient: UniverseThemeData.sky.backgroundGradient),
        );
        
        packAsync.when(
          loading: () {
            content = Stack(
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
            );
          },
          error: (e, st) {
            content = UniverseErrorState(error: e);
          },
          data: (pack) {
            _spawnInitialAtoms(pack, size);
            content = GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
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
        
        return content;
      },
    );
  }
}
