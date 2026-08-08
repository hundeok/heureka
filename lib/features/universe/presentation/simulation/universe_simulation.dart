import 'dart:math';

import 'package:flutter/material.dart';

import 'cloud_body.dart';
import 'interaction_tuning.dart';

class CollisionEvent {
  CollisionEvent(this.bodyA, this.bodyB);

  final CloudBody bodyA;
  final CloudBody bodyB;
}

class UniverseSimulation extends ChangeNotifier {
  UniverseSimulation({
    required this.screenSize,
    this.onCollision,
    this.onBodyRemoved,
    this.tuning = defaultInteractionTuning,
  });

  Size screenSize;
  final ValueChanged<CollisionEvent>? onCollision;
  final ValueChanged<String>? onBodyRemoved;
  final InteractionTuning tuning;

  final List<CloudBody> bodies = [];
  final Map<String, CloudBody> bodyById = {};
  final Map<String, List<CloudBody>> bodyByAtomId = {};
  final Set<String> activeEdgePairs = {};

  final Map<String, double> _pairCooldowns = {};
  Set<String> _visibleRelationAtomPairs = const {};

  double _time = 0;
  String? selectedAtomId;

  int get activePairCooldownCount => _pairCooldowns.length;

  void _rebuildIndexes() {
    bodyById.clear();
    bodyByAtomId.clear();
    for (final body in bodies) {
      bodyById[body.id] = body;
      bodyByAtomId.putIfAbsent(body.atomId, () => []).add(body);
    }
    _rebuildActiveEdges();
  }

  void _rebuildActiveEdges() {
    activeEdgePairs.clear();
    for (final atomPair in _visibleRelationAtomPairs) {
      final parts = atomPair.split('::');
      if (parts.length != 2) continue;
      final firstBodies = bodyByAtomId[parts[0]] ?? const [];
      final secondBodies = bodyByAtomId[parts[1]] ?? const [];
      for (final first in firstBodies) {
        for (final second in secondBodies) {
          activeEdgePairs.add(_pairKey(first.id, second.id));
        }
      }
    }
  }

  void setVisibleRelationPairs(Set<String> atomPairs) {
    _visibleRelationAtomPairs = Set.unmodifiable(atomPairs);
    _rebuildActiveEdges();
    notifyListeners();
  }

  void setSelectedAtom(String? atomId) {
    if (selectedAtomId == atomId) return;
    selectedAtomId = atomId;
    notifyListeners();
  }

  void addBody(CloudBody body) {
    if (bodyById.containsKey(body.id)) return;
    body.position = constrainPosition(body.position, body.radius);
    bodies.add(body);
    _rebuildIndexes();
    notifyListeners();
  }

  void removeBody(String bodyId) {
    bodies.removeWhere((body) => body.id == bodyId);
    _pairCooldowns.removeWhere((key, _) => key.split('::').contains(bodyId));
    _rebuildIndexes();
    notifyListeners();
  }

  Offset constrainPosition(Offset position, double radius) {
    final padding = radius + 20;
    final x = _constrainAxis(position.dx, padding, screenSize.width - padding);
    final y = _constrainAxis(position.dy, padding, screenSize.height - padding);
    return Offset(x, y);
  }

  double _constrainAxis(double value, double minimum, double maximum) {
    if (maximum < minimum) return max(0, (minimum + maximum) / 2);
    return value.clamp(minimum, maximum).toDouble();
  }

  void moveDraggedBody(CloudBody body, Offset position, Offset velocity) {
    body.position = constrainPosition(position, body.radius);
    body.velocity = velocity;
    notifyListeners();
  }

  void releaseBody(CloudBody body, Offset gestureVelocity) {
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

  void update(double dt) {
    if (dt <= 0 || dt > 0.1) return;
    _time += dt;

    _advanceBodies(dt);
    _processPairs(dt);
    _applySemanticAttraction(dt);
    _integrateAndConstrain(dt);
    _tickTimers(dt);
    notifyListeners();
  }

  void _advanceBodies(double dt) {
    for (var index = bodies.length - 1; index >= 0; index--) {
      final body = bodies[index];
      if (body.spawnProgress < 1) {
        body.spawnProgress = min(
          1,
          body.spawnProgress + dt / tuning.spawnDuration,
        );
      }
      if (body.isRemoving) {
        body.removalProgress = min(
          1,
          body.removalProgress + dt / tuning.removalDuration,
        );
        if (body.removalProgress >= 1) {
          final atomId = body.atomId;
          final bodyId = body.id;
          bodies.removeAt(index);
          _pairCooldowns.removeWhere(
            (key, _) => key.split('::').contains(bodyId),
          );
          _rebuildIndexes();
          onBodyRemoved?.call(atomId);
          continue;
        }
      }
      if (!body.isDragging) {
        final bx =
            sin(_time * tuning.idleFrequencyX + body.id.hashCode) *
            tuning.idleForce;
        final by =
            cos(_time * tuning.idleFrequencyY + body.id.hashCode) *
            tuning.idleForce;
        body.velocity += Offset(bx, by) * dt;
      }
      final spawnEase = 1 - pow(1 - body.spawnProgress, 3).toDouble();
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
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final bodyA = bodies[i];
        final bodyB = bodies[j];
        final delta = bodyB.position - bodyA.position;
        final distance = delta.distance;
        final minimumDistance = bodyA.radius + bodyB.radius + 10;
        if (distance <= 0) continue;

        if (distance < minimumDistance * 2.5) {
          final force = tuning.repulsionForce / (distance * distance);
          final push = (delta / distance) * force * dt;
          if (!bodyA.isDragging) bodyA.velocity -= push;
          if (!bodyB.isDragging) bodyB.velocity += push;
        }

        if (distance >= minimumDistance) continue;
        final overlap = minimumDistance - distance;
        final overlapRatio = overlap / minimumDistance;
        final normalFromAToB = delta / distance;
        final closingSpeed =
            (bodyA.velocity - bodyB.velocity).dx * normalFromAToB.dx +
            (bodyA.velocity - bodyB.velocity).dy * normalFromAToB.dy;
        final active =
            bodyA.isDragging ||
            bodyB.isDragging ||
            bodyA.recentReleaseTimer > 0 ||
            bodyB.recentReleaseTimer > 0;
        final pair = _pairKey(bodyA.id, bodyB.id);

        if (active &&
            overlapRatio >= tuning.collisionOverlapRatio &&
            closingSpeed >= tuning.minimumClosingSpeed &&
            !_pairCooldowns.containsKey(pair)) {
          _pairCooldowns[pair] = tuning.collisionCooldownDuration;
          onCollision?.call(CollisionEvent(bodyA, bodyB));
        }

        final correction = normalFromAToB * (overlap / 2);
        if (!bodyA.isDragging) bodyA.position -= correction;
        if (!bodyB.isDragging) bodyB.position += correction;
      }
    }
  }

  void _applySemanticAttraction(double dt) {
    for (final pair in activeEdgePairs) {
      final parts = pair.split('::');
      if (parts.length != 2) continue;
      final first = bodyById[parts[0]];
      final second = bodyById[parts[1]];
      if (first == null || second == null) continue;
      final delta = second.position - first.position;
      final distance = delta.distance;
      final target = first.radius + second.radius + 80;
      if (distance <= target || distance == 0) continue;
      final pull =
          (delta / distance) *
          tuning.semanticAttractionForce *
          (distance - target) *
          dt;
      if (!first.isDragging) first.velocity += pull;
      if (!second.isDragging) second.velocity -= pull;
    }
  }

  void _integrateAndConstrain(double dt) {
    final retention = pow(tuning.referenceFrameRetention, dt * 60).toDouble();
    for (final body in bodies) {
      if (body.isDragging) continue;
      body.position += body.velocity * dt;
      body.velocity *= retention;

      final padding = body.radius + 20;
      var flickedOut = false;
      if (body.recentReleaseTimer > 0 &&
          body.velocity.distance > tuning.flickRemovalSpeed) {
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

  void _applyBounds(CloudBody body, double padding) {
    if (screenSize.width < padding * 2) {
      body.position = Offset(screenSize.width / 2, body.position.dy);
      body.velocity = Offset(0, body.velocity.dy);
    } else if (body.position.dx < padding) {
      body.position = Offset(padding, body.position.dy);
      body.velocity = Offset(body.velocity.dx.abs(), body.velocity.dy);
    } else if (body.position.dx > screenSize.width - padding) {
      body.position = Offset(screenSize.width - padding, body.position.dy);
      body.velocity = Offset(-body.velocity.dx.abs(), body.velocity.dy);
    }

    if (screenSize.height < padding * 2) {
      body.position = Offset(body.position.dx, screenSize.height / 2);
      body.velocity = Offset(body.velocity.dx, 0);
    } else if (body.position.dy < padding) {
      body.position = Offset(body.position.dx, padding);
      body.velocity = Offset(body.velocity.dx, body.velocity.dy.abs());
    } else if (body.position.dy > screenSize.height - padding) {
      body.position = Offset(body.position.dx, screenSize.height - padding);
      body.velocity = Offset(body.velocity.dx, -body.velocity.dy.abs());
    }
  }

  void _tickTimers(double dt) {
    for (final body in bodies) {
      if (body.recentReleaseTimer > 0) {
        body.recentReleaseTimer = max(0, body.recentReleaseTimer - dt);
      }
      body.successPulseRemaining = max(0, body.successPulseRemaining - dt);
      body.failedPulseRemaining = max(0, body.failedPulseRemaining - dt);
    }
    final expired = <String>[];
    _pairCooldowns.updateAll((key, value) {
      final remaining = value - dt;
      if (remaining <= 0) expired.add(key);
      return remaining;
    });
    for (final key in expired) {
      _pairCooldowns.remove(key);
    }
  }

  static String _pairKey(String first, String second) =>
      first.compareTo(second) < 0 ? '$first::$second' : '$second::$first';
}
