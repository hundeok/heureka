import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:heureka/features/universe/presentation/simulation/universe_simulation.dart';
import 'package:heureka/features/universe/presentation/simulation/cloud_body.dart';

void main() {
  group('UniverseSimulation', () {
    late UniverseSimulation simulation;
    late List<String> removedBodies;
    late List<CollisionEvent> collisions;

    setUp(() {
      removedBodies = [];
      collisions = [];
      simulation = UniverseSimulation(
        screenSize: const Size(400, 800),
        onBodyRemoved: (id) => removedBodies.add(id),
        onCollision: (event) => collisions.add(event),
      );
    });

    test('addBody adds a body and rebuilds indexes', () {
      simulation.addBody(CloudBody(id: '1', atomId: 'a1', label: 'A', position: Offset.zero));
      expect(simulation.bodies.length, 1);
      expect(simulation.bodyById['1'], isNotNull);
      expect(simulation.bodyByAtomId['a1']?.length, 1);
    });

    test('update dt applies physics and boundary constraints', () {
      final body = CloudBody(id: '1', atomId: 'a1', label: 'A', position: const Offset(10, 10));
      // Give it velocity towards top-left to trigger boundary
      body.velocity = const Offset(-500, -500);
      simulation.addBody(body);

      // Simulation tick
      simulation.update(0.016, {});
      
      // Should bounce off padding (radius + 20) = 40 + 20 = 60
      expect(body.position.dx, greaterThanOrEqualTo(60.0));
      expect(body.position.dy, greaterThanOrEqualTo(60.0));
      // Velocity should be reversed
      expect(body.velocity.dx, greaterThan(0));
      expect(body.velocity.dy, greaterThan(0));
    });

    test('removal progress completes and fires callback', () {
      final body = CloudBody(id: '1', atomId: 'a1', label: 'A', position: const Offset(100, 100));
      body.isRemoving = true;
      simulation.addBody(body);

      // Total removal time is 0.5 seconds
      simulation.update(0.1, {});
      simulation.update(0.1, {});
      expect(body.removalProgress, closeTo(0.4, 0.01));
      expect(simulation.bodies.length, 1);

      simulation.update(0.1, {});
      simulation.update(0.1, {});
      simulation.update(0.1, {}); // total 0.5
      expect(simulation.bodies.length, 0);
      expect(removedBodies, ['a1']);
    });

    test('flick out triggers removal', () {
      final body = CloudBody(id: '1', atomId: 'a1', label: 'A', position: const Offset(50, 50));
      body.velocity = const Offset(-2000, 0); // Fast velocity leftward
      body.recentReleaseTimer = 0.5; // Simulate recent drop
      simulation.addBody(body);

      simulation.update(0.016, {});
      expect(body.isRemoving, isTrue);
    });

    test('collision cooldown prevents multiple triggers', () {
      final bodyA = CloudBody(id: '1', atomId: 'a1', label: 'A', position: const Offset(100, 100));
      final bodyB = CloudBody(id: '2', atomId: 'a2', label: 'B', position: const Offset(102, 100));
      
      bodyA.recentReleaseTimer = 0.5; // One must be active to trigger semantic collision
      simulation.addBody(bodyA);
      simulation.addBody(bodyB);

      // Tick 1
      simulation.update(0.016, {});
      expect(collisions.length, 1);
      expect(bodyA.collisionCooldown, greaterThan(0));

      // Tick 2
      simulation.update(0.016, {});
      expect(collisions.length, 1, reason: 'Cooldown should prevent multiple collisions');
    });
  });
}
