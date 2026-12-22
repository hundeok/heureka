import 'dart:math';

import 'package:flutter/material.dart';

import 'cloud_body.dart';
import 'interaction_tuning.dart';
import 'spatial_grid.dart';
import 'spatial_metrics.dart';

class CollisionEvent {
  CollisionEvent(this.bodyA, this.bodyB);

  final CloudBody bodyA;
  final CloudBody bodyB;
}

/// Pre-resolved active semantic edge between two live [CloudBody] instances.
/// Rebuilt only when membership or relation sets change so 120Hz physics and
/// painting perform zero string splitting or map lookups.
class ResolvedEdge {
  const ResolvedEdge({
    required this.first,
    required this.second,
    required this.normalization,
    required this.denseVisible,
  });

  final CloudBody first;
  final CloudBody second;
  final double normalization;
  final bool denseVisible;
}

class UniverseSimulation extends ChangeNotifier {
  UniverseSimulation({
    required this.screenSize,
    this.safeInsets = EdgeInsets.zero,
    this.onCollision,
    this.onBodyRemoved,
    this.tuning = defaultInteractionTuning,
  }) : _modeledScreenSize = screenSize,
       _modeledSafeInsets = safeInsets,
       _stepRetention = pow(
         tuning.referenceFrameRetention,
         fixedStep * 60,
       ).toDouble();

  Size screenSize;
  EdgeInsets safeInsets;
  final ValueChanged<CollisionEvent>? onCollision;
  final ValueChanged<String>? onBodyRemoved;
  final InteractionTuning tuning;

  final List<CloudBody> bodies = [];
  final Map<String, CloudBody> bodyById = {};
  final Map<String, List<CloudBody>> bodyByAtomId = {};
  final Set<String> activeEdgePairs = {};
  final List<ResolvedEdge> resolvedEdges = [];

  final Map<String, double> _pairCooldowns = {};
  final List<String> _expiredCooldownKeys = [];
  Set<String> _visibleRelationAtomPairs = const {};
  final SpatialGrid _spatialGrid = SpatialGrid(cellSize: 220);
  final Map<String, int> _degrees = {};
  final Map<String, int> _clusters = {};
  final Map<int, Offset> _clusterAnchors = {};

  double _time = 0;
  double _accumulator = 0;
  double _ambientWakeTimer = 0;
  Size _modeledScreenSize;
  EdgeInsets _modeledSafeInsets;
  int _membershipVersion = 0;
  static const fixedStep = 1 / 120;
  final double _stepRetention;
  String? selectedAtomId;

  int get membershipVersion => _membershipVersion;
  int get activePairCooldownCount => _pairCooldowns.length;
  int get sleepingBodyCount {
    var count = 0;
    for (var i = 0; i < bodies.length; i++) {
      if (bodies[i].isSleeping) count++;
    }
    return count;
  }

  SpatialMetrics get spatialMetrics =>
      SpatialMetrics.measure(bodies, screenSize);
  double semanticNormalizationFor(String first, String second) =>
      1 / sqrt(max(1, (_degrees[first] ?? 1) * (_degrees[second] ?? 1)));

  void _rebuildIndexes() {
    bodyById.clear();
    bodyByAtomId.clear();
    for (final body in bodies) {
      bodyById[body.id] = body;
      bodyByAtomId.putIfAbsent(body.atomId, () => []).add(body);
    }
    _rebuildSpatialModel();
    _rebuildActiveEdges();
  }

  void _rebuildActiveEdges() {
    activeEdgePairs.clear();
    resolvedEdges.clear();
    for (final atomPair in _visibleRelationAtomPairs) {
      final parts = atomPair.split('::');
      if (parts.length != 2) continue;
      final firstBodies = bodyByAtomId[parts[0]] ?? const [];
      final secondBodies = bodyByAtomId[parts[1]] ?? const [];
      for (final first in firstBodies) {
        for (final second in secondBodies) {
          final pair = _pairKey(first.id, second.id);
          if (activeEdgePairs.add(pair)) {
            resolvedEdges.add(
              ResolvedEdge(
                first: first,
                second: second,
                normalization: semanticNormalizationFor(
                  first.atomId,
                  second.atomId,
                ),
                denseVisible: pair.hashCode.abs() % 4 == 0,
              ),
            );
          }
        }
      }
    }
  }

  void setVisibleRelationPairs(Set<String> atomPairs) {
    _visibleRelationAtomPairs = Set.unmodifiable(atomPairs);
    _rebuildSpatialModel();
    _rebuildActiveEdges();
    _wakeAll();
    notifyListeners();
  }

  void setSelectedAtom(String? atomId) {
    if (selectedAtomId == atomId) return;
    selectedAtomId = atomId;
    if (atomId != null) {
      for (final body in bodies) {
        if (body.atomId == atomId || _isRelatedTo(atomId, body.atomId)) {
          _wake(body);
        }
      }
    }
    notifyListeners();
  }

  void addBody(CloudBody body) {
    if (bodyById.containsKey(body.id)) return;
    body.position = constrainPosition(
      body.position,
      body.radius,
      horizontalHalfExtent: body.visualHalfWidth,
    );
    bodies.add(body);
    body.previousPosition = body.position;
    _membershipVersion++;
    _wake(body);
    _rebuildIndexes();
    notifyListeners();
  }

  void clearAllBodies() {
    if (bodies.isEmpty && _pairCooldowns.isEmpty) return;
    bodies.clear();
    _pairCooldowns.clear();
    _visibleRelationAtomPairs = const {};
    selectedAtomId = null;
    _membershipVersion++;
    _rebuildIndexes();
    notifyListeners();
  }

  void removeBody(String bodyId) {
    final before = bodies.length;
    bodies.removeWhere((body) => body.id == bodyId);
    _pairCooldowns.removeWhere((key, _) => key.split('::').contains(bodyId));
    if (bodies.length != before) _membershipVersion++;
    _rebuildIndexes();
    notifyListeners();
  }

  /// Gently evaporates a body out of the sky (used by Living Sliding Window).
  void beginGracefulRemoval(String bodyId) {
    final body = bodyById[bodyId];
    if (body == null || body.isRemoving) return;
    body.isRemoving = true;
    _wake(body);
    final center = screenSize.center(Offset.zero);
    final outward = body.position - center;
    if (outward.distance > 1) {
      body.velocity += (outward / outward.distance) * 42;
    }
    notifyListeners();
  }

  void setKeptAtoms(Set<String> keptAtomIds) {
    var changed = false;
    for (final body in bodies) {
      final kept = keptAtomIds.contains(body.atomId);
      if (body.isKept != kept) {
        body.isKept = kept;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// Replaces body labels in-place (preserving live positions, velocities, and
  /// spawn progress) when switching display language (`EN ↔ 한국어`), updating
  /// precomputed cloud geometry & active edge references atomically.
  void relabelBodies(String Function(CloudBody body) resolveLabel) {
    var changed = false;
    for (var i = 0; i < bodies.length; i++) {
      final old = bodies[i];
      final nextLabel = resolveLabel(old);
      if (nextLabel == old.label) continue;
      final replacement =
          CloudBody(
              id: old.id,
              atomId: old.atomId,
              label: nextLabel,
              position: old.position,
              velocity: old.velocity,
              radius: old.radius,
              opacity: old.opacity,
              scale: old.scale,
              isDragging: old.isDragging,
              isRemoving: old.isRemoving,
              isSynthesis: old.isSynthesis,
              isKept: old.isKept,
              categoryIndex: old.categoryIndex,
              rarityLevel: old.rarityLevel,
            )
            ..spawnProgress = old.spawnProgress
            ..removalProgress = old.removalProgress
            ..successPulseRemaining = old.successPulseRemaining
            ..failedPulseRemaining = old.failedPulseRemaining
            ..isSleeping = old.isSleeping
            ..stillDuration = old.stillDuration
            ..previousPosition = old.previousPosition
            ..wasRecentlyDragged = old.wasRecentlyDragged
            ..recentReleaseTimer = old.recentReleaseTimer;
      replacement.position = constrainPosition(
        replacement.position,
        replacement.radius,
        horizontalHalfExtent: replacement.visualHalfWidth,
      );
      bodies[i] = replacement;
      changed = true;
    }
    if (changed) {
      _membershipVersion++;
      _rebuildIndexes();
      notifyListeners();
    }
  }

  Offset constrainPosition(
    Offset position,
    double radius, {
    double? horizontalHalfExtent,
  }) {
    final padX = max(radius + 16, (horizontalHalfExtent ?? radius) + 14);
    final padY = radius + 16;
    final minX = safeInsets.left + padX;
    final maxX = screenSize.width - safeInsets.right - padX;
    final minY = safeInsets.top + padY;
    final maxY = screenSize.height - safeInsets.bottom - padY;
    final x = _constrainAxis(position.dx, minX, maxX);
    final y = _constrainAxis(position.dy, minY, maxY);
    return Offset(x, y);
  }

  double _constrainAxis(double value, double minimum, double maximum) {
    if (maximum < minimum) return max(0, (minimum + maximum) / 2);
    return value.clamp(minimum, maximum).toDouble();
  }

  void moveDraggedBody(CloudBody body, Offset position, Offset velocity) {
    _wake(body);
    body.position = constrainPosition(
      position,
      body.radius,
      horizontalHalfExtent: body.visualHalfWidth,
    );
    body.velocity = velocity;
    notifyListeners();
  }

  void releaseBody(CloudBody body, Offset gestureVelocity) {
    _wake(body);
    body.isDragging = false;
    body.recentReleaseTimer = tuning.recentReleaseDuration;
    var velocity = gestureVelocity * tuning.releaseVelocityMultiplier;
    final speed = velocity.distance;
    if (speed < tuning.minimumReleaseSpeed) {
      velocity = Offset.zero;
    } else if (speed > tuning.maximumReleaseSpeed) {
      velocity = velocity / speed * tuning.maximumReleaseSpeed;
    }
    body.velocity = velocity;
  }

  void markCombinationFeedback(
    CloudBody first,
    CloudBody second, {
    required bool successful,
  }) {
    if (successful) {
      first.successPulseRemaining = tuning.successPulseDuration;
      second.successPulseRemaining = tuning.successPulseDuration;
      return;
    }
    first.failedPulseRemaining = tuning.failedPulseDuration;
    second.failedPulseRemaining = tuning.failedPulseDuration;
    final delta = first.position - second.position;
    if (delta.distance > 0) {
      final separation = delta / delta.distance * 85;
      if (!first.isDragging) first.velocity += separation;
      if (!second.isDragging) second.velocity -= separation;
    }
  }

  bool get hasActiveMotion {
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      if (!body.isSleeping ||
          body.isDragging ||
          body.isRemoving ||
          body.spawnProgress < 1 ||
          body.successPulseRemaining > 0 ||
          body.failedPulseRemaining > 0) {
        return true;
      }
    }
    return false;
  }

  void update(double dt) {
    if (dt <= 0) return;
    final clampedDt = dt > 0.1 ? fixedStep * 4 : dt;
    final hadMotionBefore = hasActiveMotion;
    _accumulator = min(_accumulator + clampedDt, fixedStep * 12);
    var stepped = false;
    while (_accumulator >= fixedStep) {
      _step(fixedStep);
      _accumulator -= fixedStep;
      stepped = true;
    }
    if (stepped && (hadMotionBefore || hasActiveMotion)) {
      notifyListeners();
    }
  }

  void _step(double dt) {
    if (_modeledScreenSize != screenSize || _modeledSafeInsets != safeInsets) {
      _modeledScreenSize = screenSize;
      _modeledSafeInsets = safeInsets;
      _rebuildSpatialModel();
      _wakeAll();
    }
    _time += dt;
    _ambientWakeTimer += dt;
    if (_ambientWakeTimer >= 4.8) {
      _ambientWakeTimer = 0;
      final sleeping = bodies.where((body) => body.isSleeping).toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      if (sleeping.isNotEmpty) {
        final index = (_time ~/ 4.8) % sleeping.length;
        _wake(sleeping[index]);
      }
    }
    _advanceBodies(dt);
    _spatialGrid.rebuild(bodies);
    _processPairs(dt);
    _applyDistributedField(dt);
    _applySemanticAttraction(dt);
    _integrateAndConstrain(dt);
    _tickTimers(dt);
    _updateSleep(dt);
  }

  void _advanceBodies(double dt) {
    final invSpawnDuration = 1.0 / tuning.spawnDuration;
    final invRemovalDuration = 1.0 / tuning.removalDuration;
    final timeFreqX = _time * tuning.idleFrequencyX;
    final timeFreqY = _time * tuning.idleFrequencyY;

    for (var index = bodies.length - 1; index >= 0; index--) {
      final body = bodies[index];
      if (body.spawnProgress < 1) {
        body.spawnProgress = min(1, body.spawnProgress + dt * invSpawnDuration);
      }
      if (body.isRemoving) {
        body.removalProgress = min(
          1,
          body.removalProgress + dt * invRemovalDuration,
        );
        if (body.removalProgress >= 1) {
          final atomId = body.atomId;
          final bodyId = body.id;
          bodies.removeAt(index);
          _pairCooldowns.removeWhere(
            (key, _) => key.split('::').contains(bodyId),
          );
          _membershipVersion++;
          _rebuildIndexes();
          onBodyRemoved?.call(atomId);
          continue;
        }
      }
      if (!body.isDragging && !body.isSleeping) {
        final bx = sin(timeFreqX + body.idlePhase) * tuning.idleForce;
        final by = cos(timeFreqY + body.idlePhase) * tuning.idleForce;
        body.velocity = Offset(
          body.velocity.dx + bx * dt,
          body.velocity.dy + by * dt,
        );
      }
      final rem = 1.0 - body.spawnProgress;
      final spawnEase = 1.0 - rem * rem * rem;
      var interactionScale = 0.84 + 0.16 * spawnEase;
      if (body.successPulseRemaining > 0) {
        final progress =
            1 - body.successPulseRemaining / tuning.successPulseDuration;
        interactionScale += sin(pi * progress) * 0.08;
      }
      if (body.failedPulseRemaining > 0) {
        final progress =
            1 - body.failedPulseRemaining / tuning.failedPulseDuration;
        interactionScale -= sin(pi * progress) * 0.035;
      }
      if (body.atomId == selectedAtomId) interactionScale += 0.035;
      body.scale = interactionScale;
    }
  }

  void _processPairs(double dt) {
    final repulsion = tuning.repulsionForce;
    final overlapThreshold = tuning.collisionOverlapRatio;
    final minClosing = tuning.minimumClosingSpeed;

    _spatialGrid.forEachCandidatePair((bodyA, bodyB) {
      final dx = bodyB.position.dx - bodyA.position.dx;
      final dy = bodyB.position.dy - bodyA.position.dy;
      final distSq = dx * dx + dy * dy;
      if (distSq <= 0) return;

      final minimumDistance = bodyA.radius + bodyB.radius + 14;
      final maxRange = minimumDistance * 2.5;
      if (distSq >= maxRange * maxRange) return;

      final distance = sqrt(distSq);
      final invDistance = 1.0 / distance;
      final nx = dx * invDistance;
      final ny = dy * invDistance;

      final pushMag = (repulsion / distSq) * dt;
      final pushX = nx * pushMag;
      final pushY = ny * pushMag;
      if (!bodyA.isDragging) {
        bodyA.velocity = Offset(
          bodyA.velocity.dx - pushX,
          bodyA.velocity.dy - pushY,
        );
      }
      if (!bodyB.isDragging) {
        bodyB.velocity = Offset(
          bodyB.velocity.dx + pushX,
          bodyB.velocity.dy + pushY,
        );
      }
      if (pushMag > 0.08) {
        _wake(bodyA);
        _wake(bodyB);
      }

      if (distance >= minimumDistance) return;
      final overlap = minimumDistance - distance;
      final overlapRatio = overlap / minimumDistance;
      final active =
          bodyA.isDragging ||
          bodyB.isDragging ||
          bodyA.recentReleaseTimer > 0 ||
          bodyB.recentReleaseTimer > 0;

      if (active && overlapRatio >= overlapThreshold) {
        final closingSpeed =
            (bodyA.velocity.dx - bodyB.velocity.dx) * nx +
            (bodyA.velocity.dy - bodyB.velocity.dy) * ny;
        if (closingSpeed >= minClosing) {
          final pair = _pairKey(bodyA.id, bodyB.id);
          if (!_pairCooldowns.containsKey(pair)) {
            _pairCooldowns[pair] = tuning.collisionCooldownDuration;
            onCollision?.call(CollisionEvent(bodyA, bodyB));
          }
        }
      }

      final corrX = nx * (overlap * 0.5);
      final corrY = ny * (overlap * 0.5);
      if (!bodyA.isDragging) {
        bodyA.position = constrainPosition(
          Offset(bodyA.position.dx - corrX, bodyA.position.dy - corrY),
          bodyA.radius,
          horizontalHalfExtent: bodyA.visualHalfWidth,
        );
        if (overlap > 0.5) _wake(bodyA);
      }
      if (!bodyB.isDragging) {
        bodyB.position = constrainPosition(
          Offset(bodyB.position.dx + corrX, bodyB.position.dy + corrY),
          bodyB.radius,
          horizontalHalfExtent: bodyB.visualHalfWidth,
        );
        if (overlap > 0.5) _wake(bodyB);
      }
    });
  }

  void _applySemanticAttraction(double dt) {
    final basePull = tuning.semanticAttractionForce * dt;
    for (var i = 0; i < resolvedEdges.length; i++) {
      final edge = resolvedEdges[i];
      final first = edge.first;
      final second = edge.second;
      final firstMobile = !first.isDragging && !first.isSleeping;
      final secondMobile = !second.isDragging && !second.isSleeping;
      if (!firstMobile && !secondMobile) continue;

      final dx = second.position.dx - first.position.dx;
      final dy = second.position.dy - first.position.dy;
      final target = first.radius + second.radius + 80;
      final distSq = dx * dx + dy * dy;
      if (distSq <= target * target) continue;

      final distance = sqrt(distSq);
      final scale =
          (basePull * edge.normalization * (distance - target)) / distance;
      final pullX = dx * scale;
      final pullY = dy * scale;
      if (firstMobile) {
        first.velocity = Offset(
          first.velocity.dx + pullX,
          first.velocity.dy + pullY,
        );
      }
      if (secondMobile) {
        second.velocity = Offset(
          second.velocity.dx - pullX,
          second.velocity.dy - pullY,
        );
      }
    }
  }

  void _applyDistributedField(double dt) {
    if (bodies.isEmpty || screenSize.isEmpty) return;
    final areaPerBody = screenSize.width * screenSize.height / bodies.length;
    final spacing = sqrt(areaPerBody).clamp(105, 250).toDouble();
    final localRadius = min(spacing * 0.48, 92.0);
    final fieldStep = (0.42 + bodies.length / 90).clamp(0.42, 0.82) * dt;
    final center = Offset(screenSize.width * 0.5, screenSize.height * 0.5);

    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      if (body.isDragging || body.isSleeping) continue;
      final anchor = _clusterAnchors[_clusters[body.atomId] ?? 0] ?? center;
      final target = constrainPosition(
        Offset(
          anchor.dx + body.fieldUnitCos * localRadius,
          anchor.dy + body.fieldUnitSin * localRadius,
        ),
        body.radius,
        horizontalHalfExtent: body.visualHalfWidth,
      );
      body.velocity = Offset(
        body.velocity.dx + (target.dx - body.position.dx) * fieldStep,
        body.velocity.dy + (target.dy - body.position.dy) * fieldStep,
      );
    }
  }

  void _integrateAndConstrain(double dt) {
    final retention = _stepRetention;
    final flickSpeedSq = tuning.flickRemovalSpeed * tuning.flickRemovalSpeed;
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      if (body.isDragging || body.isSleeping) continue;
      body.position = Offset(
        body.position.dx + body.velocity.dx * dt,
        body.position.dy + body.velocity.dy * dt,
      );
      body.velocity = Offset(
        body.velocity.dx * retention,
        body.velocity.dy * retention,
      );

      final padding = body.radius + 20;
      var flickedOut = false;
      if (body.recentReleaseTimer > 0 &&
          body.velocity.distanceSquared > flickSpeedSq) {
        if (body.position.dx < padding * 2 && body.velocity.dx < 0) {
          flickedOut = true;
        }
        if (body.position.dx > screenSize.width - padding * 2 &&
            body.velocity.dx > 0) {
          flickedOut = true;
        }
        if (body.position.dy < padding * 2 && body.velocity.dy < 0) {
          flickedOut = true;
        }
        if (body.position.dy > screenSize.height - padding * 2 &&
            body.velocity.dy > 0) {
          flickedOut = true;
        }
      }
      if (flickedOut && !body.isRemoving) {
        body.isRemoving = true;
        continue;
      }
      if (body.isRemoving) continue;
      _applyBounds(body, padding);
    }
  }

  void _rebuildSpatialModel() {
    _degrees.clear();
    final adjacency = <String, Set<String>>{};
    for (final pair in _visibleRelationAtomPairs) {
      final parts = pair.split('::');
      if (parts.length != 2) continue;
      adjacency.putIfAbsent(parts[0], () => {}).add(parts[1]);
      adjacency.putIfAbsent(parts[1], () => {}).add(parts[0]);
    }
    for (final body in bodies) {
      _degrees[body.atomId] = adjacency[body.atomId]?.length ?? 0;
    }

    _clusters.clear();
    final remaining = bodies.map((body) => body.atomId).toSet();
    final maxClusterSize = max(3, sqrt(max(1, bodies.length)).ceil());
    var cluster = 0;
    while (remaining.isNotEmpty) {
      final seed = remaining.toList()..sort();
      final queue = <String>[seed.first];
      var assigned = 0;
      while (queue.isNotEmpty && assigned < maxClusterSize) {
        final atomId = queue.removeAt(0);
        if (!remaining.remove(atomId)) continue;
        _clusters[atomId] = cluster;
        assigned++;
        final neighbors =
            (adjacency[atomId] ?? {}).where(remaining.contains).toList()
              ..sort();
        queue.addAll(neighbors);
      }
      cluster++;
    }
    _clusterAnchors.clear();
    final columns = max(
      1,
      sqrt(cluster * screenSize.width / max(1, screenSize.height)).ceil(),
    );
    final rows = max(1, (cluster / columns).ceil());
    final topInset = max(
      safeInsets.top + 36,
      screenSize.height >= 1000 ? 125.0 : 185.0,
    );
    final bottomInset = max(
      safeInsets.bottom + 36,
      screenSize.height >= 1000 ? 110.0 : 120.0,
    );
    final usableHeight = max(1.0, screenSize.height - topInset - bottomInset);
    for (var index = 0; index < cluster; index++) {
      final column = index % columns;
      final row = index ~/ columns;
      final jitterX = (_stableUnit('cluster-$index', 3) - 0.5) * 0.08;
      final jitterY = (_stableUnit('cluster-$index', 7) - 0.5) * 0.08;
      _clusterAnchors[index] = Offset(
        screenSize.width * ((column + 0.5) / columns + jitterX),
        topInset + usableHeight * ((row + 0.5) / rows + jitterY),
      );
    }
  }

  bool _isRelatedTo(String first, String second) =>
      _visibleRelationAtomPairs.contains(_pairKey(first, second));

  double _stableUnit(String value, int salt) {
    var hash = 17 + salt;
    for (final unit in value.codeUnits) {
      hash = 0x1fffffff & (hash * 31 + unit);
    }
    return (hash % 10000) / 10000;
  }

  void _updateSleep(double dt) {
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      if (body.isDragging ||
          body.atomId == selectedAtomId ||
          body.recentReleaseTimer > 0 ||
          body.isRemoving) {
        _wake(body);
        continue;
      }
      if (body.velocity.distanceSquared < 25) {
        body.stillDuration += dt;
        if (body.stillDuration >= 2.4) {
          body.isSleeping = true;
          body.velocity = Offset.zero;
        }
      } else {
        body.stillDuration = 0;
      }
      body.previousPosition = body.position;
    }
  }

  void _wake(CloudBody body) {
    body.isSleeping = false;
    body.stillDuration = 0;
  }

  void _wakeAll() {
    for (var i = 0; i < bodies.length; i++) {
      _wake(bodies[i]);
    }
  }

  void _applyBounds(CloudBody body, double padding) {
    final padX = max(padding, body.visualHalfWidth + 14);
    final minX = safeInsets.left + padX;
    final maxX = screenSize.width - safeInsets.right - padX;
    if (maxX < minX) {
      body.position = Offset((minX + maxX) / 2, body.position.dy);
      body.velocity = Offset(0, body.velocity.dy);
    } else if (body.position.dx < minX) {
      body.position = Offset(minX, body.position.dy);
      body.velocity = Offset(body.velocity.dx.abs(), body.velocity.dy);
    } else if (body.position.dx > maxX) {
      body.position = Offset(maxX, body.position.dy);
      body.velocity = Offset(-body.velocity.dx.abs(), body.velocity.dy);
    }

    final minY = safeInsets.top + padding;
    final maxY = screenSize.height - safeInsets.bottom - padding;
    if (maxY < minY) {
      body.position = Offset(body.position.dx, (minY + maxY) / 2);
      body.velocity = Offset(body.velocity.dx, 0);
    } else if (body.position.dy < minY) {
      body.position = Offset(body.position.dx, minY);
      body.velocity = Offset(body.velocity.dx, body.velocity.dy.abs());
    } else if (body.position.dy > maxY) {
      body.position = Offset(body.position.dx, maxY);
      body.velocity = Offset(body.velocity.dx, -body.velocity.dy.abs());
    }
  }

  void _tickTimers(double dt) {
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      if (body.recentReleaseTimer > 0) {
        final remaining = body.recentReleaseTimer - dt;
        body.recentReleaseTimer = remaining <= 1e-9 ? 0 : remaining;
      }
      if (body.successPulseRemaining > 0) {
        body.successPulseRemaining = max(0, body.successPulseRemaining - dt);
      }
      if (body.failedPulseRemaining > 0) {
        body.failedPulseRemaining = max(0, body.failedPulseRemaining - dt);
      }
    }
    if (_pairCooldowns.isEmpty) return;
    _expiredCooldownKeys.clear();
    _pairCooldowns.updateAll((key, value) {
      final remaining = value - dt;
      if (remaining <= 1e-9) _expiredCooldownKeys.add(key);
      return remaining;
    });
    for (var i = 0; i < _expiredCooldownKeys.length; i++) {
      _pairCooldowns.remove(_expiredCooldownKeys[i]);
    }
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}
