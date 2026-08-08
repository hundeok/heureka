import 'dart:math';
import 'package:flutter/material.dart';
import 'cloud_body.dart';

class CollisionEvent {
  final CloudBody bodyA;
  final CloudBody bodyB;
  CollisionEvent(this.bodyA, this.bodyB);
}

class UniverseSimulation extends ChangeNotifier {
  UniverseSimulation({
    required this.screenSize, 
    this.onCollision, 
    this.onBodyRemoved
  });

  Size screenSize;
  final Function(CollisionEvent)? onCollision;
  final Function(String)? onBodyRemoved; // atomId
  
  final List<CloudBody> bodies = [];
  
  // Fast Lookups
  final Map<String, CloudBody> bodyById = {};
  final Map<String, List<CloudBody>> bodyByAtomId = {};
  final Set<String> activeEdgePairs = {}; // 'minId::maxId'

  final double repulsionForce = 5000.0;
  final double attractionForce = 2.0;
  final double damping = 0.95;
  final double brownianForce = 30.0;
  
  double _time = 0.0;
  final double removalDuration = 0.5; // seconds
  final double spawnDuration = 0.5; // seconds

  void _rebuildIndexes() {
    bodyById.clear();
    bodyByAtomId.clear();
    for (final body in bodies) {
      bodyById[body.id] = body;
      bodyByAtomId.putIfAbsent(body.atomId, () => []).add(body);
    }
  }

  void _rebuildEdges(Map<String, List<String>> activeEdgesGraph) {
    activeEdgePairs.clear();
    for (final body in bodies) {
      final related = activeEdgesGraph[body.atomId] ?? [];
      for (final targetId in related) {
        final others = bodyByAtomId[targetId];
        if (others == null) continue;
        for (final other in others) {
          final minId = body.id.compareTo(other.id) < 0 ? body.id : other.id;
          final maxId = body.id.compareTo(other.id) < 0 ? other.id : body.id;
          activeEdgePairs.add('$minId::$maxId');
        }
      }
    }
  }

  // To be called by the Canvas when syncing with SessionController
  void syncState(Set<String> visibleAtomIds, Map<String, List<String>> activeEdgesGraph, dynamic pack) {
    // Add missing bodies
    for (final atomId in visibleAtomIds) {
      if (bodyByAtomId[atomId] == null || bodyByAtomId[atomId]!.isEmpty) {
        // We need to create a new body. We rely on the caller to provide a deterministic initial position?
        // Wait, Canvas will call addBody manually to control position, or we spawn it randomly here.
        // Let's rely on Canvas for explicit spawning.
      }
    }
  }

  void addBody(CloudBody body) {
    bodies.add(body);
    _rebuildIndexes();
    notifyListeners();
  }
  
  void removeBody(String bodyId) {
    bodies.removeWhere((b) => b.id == bodyId);
    _rebuildIndexes();
    notifyListeners();
  }

  void rebuildEdges(Map<String, List<String>> activeEdgesGraph) {
    _rebuildEdges(activeEdgesGraph);
  }

  void update(double dt, Map<String, List<String>> activeEdgesGraph) {
    if (dt <= 0 || dt > 0.1) return;
    _time += dt;

    // Pass 1: Progress (Spawn and Removal) and Environmental forces
    for (int i = bodies.length - 1; i >= 0; i--) {
      final body = bodies[i];
      
      // Update Spawn
      if (body.spawnProgress < 1.0) {
        body.spawnProgress = min(1.0, body.spawnProgress + dt / spawnDuration);
      }
      
      // Update Removal
      if (body.isRemoving) {
        body.removalProgress = min(1.0, body.removalProgress + dt / removalDuration);
        if (body.removalProgress >= 1.0) {
          final removedAtomId = body.atomId;
          bodies.removeAt(i);
          _rebuildIndexes();
          _rebuildEdges(activeEdgesGraph);
          if (onBodyRemoved != null) {
            onBodyRemoved!(removedAtomId);
          }
          continue; // skip further physics for this body
        }
      }

      if (!body.isDragging) {
        final bx = sin(_time * 0.5 + body.id.hashCode) * brownianForce;
        final by = cos(_time * 0.4 + body.id.hashCode) * brownianForce;
        body.velocity += Offset(bx, by) * dt;
      }
    }

    // Pass 2: Pair interactions (Repulsion & Collisions)
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final bodyA = bodies[i];
        final bodyB = bodies[j];
        
        final diff = bodyA.position - bodyB.position;
        final dist = diff.distance;
        final minDistance = bodyA.radius + bodyB.radius + 10.0;
        
        if (dist > 0 && dist < minDistance * 2.5) {
          final force = repulsionForce / (dist * dist);
          final push = (diff / dist) * force * dt;
          if (!bodyA.isDragging) bodyA.velocity += push;
          if (!bodyB.isDragging) bodyB.velocity -= push;
        }
        
        if (dist < minDistance && dist > 0) {
          final overlap = minDistance - dist;
          final correction = (diff / dist) * (overlap / 2.0);
          if (!bodyA.isDragging) bodyA.position += correction;
          if (!bodyB.isDragging) bodyB.position -= correction;
          
          final overlapRatio = overlap / minDistance;
          final aActive = bodyA.isDragging || bodyA.recentReleaseTimer > 0;
          final bActive = bodyB.isDragging || bodyB.recentReleaseTimer > 0;
          
          if (overlapRatio >= 0.18 && (aActive || bActive)) {
            if (bodyA.collisionCooldown <= 0 && bodyB.collisionCooldown <= 0) {
              bodyA.collisionCooldown = 2.0;
              bodyB.collisionCooldown = 2.0;
              if (onCollision != null) {
                onCollision!(CollisionEvent(bodyA, bodyB));
              }
            }
          }
        }
      }
    }

    // Pass 3: Apply semantic attraction
    for (var i = 0; i < bodies.length; i++) {
      final body = bodies[i];
      final related = activeEdgesGraph[body.atomId] ?? [];
      if (related.isEmpty) continue;
      
      for (var j = 0; j < bodies.length; j++) {
        if (i == j) continue;
        final otherBody = bodies[j];
        if (related.contains(otherBody.atomId)) {
          final diff = otherBody.position - body.position;
          final dist = diff.distance;
          final targetDist = body.radius + otherBody.radius + 80.0;
          if (dist > targetDist) {
            final pull = (diff / dist) * attractionForce * (dist - targetDist) * dt;
            if (!body.isDragging) body.velocity += pull;
          }
        }
      }
    }

    // Pass 4: Boundaries and Flick
    for (final body in bodies) {
      if (body.isDragging) continue;
      
      body.position += body.velocity * dt;
      body.velocity *= damping;

      final padding = body.radius + 20.0;
      
      bool flickedOut = false;
      if (body.recentReleaseTimer > 0 && body.velocity.distance > 1500) {
         if (body.position.dx < padding * 2 && body.velocity.dx < 0) flickedOut = true;
         if (body.position.dx > screenSize.width - padding * 2 && body.velocity.dx > 0) flickedOut = true;
         if (body.position.dy < padding * 2 && body.velocity.dy < 0) flickedOut = true;
         if (body.position.dy > screenSize.height - padding * 2 && body.velocity.dy > 0) flickedOut = true;
      }

      if (flickedOut && !body.isRemoving) {
        body.isRemoving = true;
      } else if (!body.isRemoving) {
        if (body.position.dx < padding) {
          body.position = Offset(padding, body.position.dy);
          body.velocity = Offset(body.velocity.dx.abs(), body.velocity.dy);
        } else if (body.position.dx > screenSize.width - padding) {
          body.position = Offset(screenSize.width - padding, body.position.dy);
          body.velocity = Offset(-body.velocity.dx.abs(), body.velocity.dy);
        }
        
        if (body.position.dy < padding) {
          body.position = Offset(body.position.dx, padding);
          body.velocity = Offset(body.velocity.dx, body.velocity.dy.abs());
        } else if (body.position.dy > screenSize.height - padding) {
          body.position = Offset(body.position.dx, screenSize.height - padding);
          body.velocity = Offset(body.velocity.dx, -body.velocity.dy.abs());
        }
      }
    }

    // Pass 5: Tick cooldowns
    for (final body in bodies) {
      if (body.collisionCooldown > 0) body.collisionCooldown -= dt;
      if (body.recentReleaseTimer > 0) body.recentReleaseTimer -= dt;
    }

    notifyListeners();
  }
}
