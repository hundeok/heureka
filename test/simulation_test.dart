import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/features/universe/presentation/simulation/cloud_body.dart';
import 'package:heureka/features/universe/presentation/simulation/universe_simulation.dart';

CloudBody body(
  String id,
  Offset position, {
  Offset velocity = Offset.zero,
  bool dragging = false,
  double recentRelease = 0,
}) {
  final result = CloudBody(
    id: id,
    atomId: id,
    label: id,
    position: position,
    velocity: velocity,
    isDragging: dragging,
  );
  result.recentReleaseTimer = recentRelease;
  return result;
}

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
        onBodyRemoved: removedBodies.add,
        onCollision: collisions.add,
      );
    });

    test('addBody indexes bodies and active semantic relations', () {
      simulation.setVisibleRelationPairs({'a::b'});
      simulation.addBody(body('a', const Offset(100, 100)));
      simulation.addBody(body('b', const Offset(300, 100)));

      expect(simulation.bodyById['a'], isNotNull);
      expect(simulation.activeEdgePairs, {'a::b'});
    });

    test('passive or held overlap does not fuse', () {
      simulation.addBody(body('a', const Offset(100, 100)));
      simulation.addBody(body('b', const Offset(160, 100)));
      simulation.update(0.016);
      expect(collisions, isEmpty);

      simulation.bodies.first
        ..isDragging = true
        ..velocity = Offset.zero
        ..position = const Offset(100, 100);
      simulation.bodies.last.position = const Offset(160, 100);
      simulation.update(0.016);
      expect(collisions, isEmpty);
    });

    test(
      'closing intentional collision fuses but separating motion does not',
      () {
        final first = body(
          'a',
          const Offset(100, 100),
          velocity: const Offset(100, 0),
          dragging: true,
        );
        final second = body('b', const Offset(160, 100));
        simulation
          ..addBody(first)
          ..addBody(second)
          ..update(0.016);
        expect(collisions, hasLength(1));

        final separatingSimulation = UniverseSimulation(
          screenSize: const Size(400, 800),
          onCollision: collisions.add,
        );
        separatingSimulation
          ..addBody(
            body(
              'c',
              const Offset(100, 100),
              velocity: const Offset(-100, 0),
              recentRelease: 0.5,
            ),
          )
          ..addBody(body('d', const Offset(160, 100)))
          ..update(0.016);
        expect(collisions, hasLength(1));
      },
    );

    test('pair cooldown suppresses A+B without blocking A+C', () {
      final first = body(
        'a',
        const Offset(100, 100),
        velocity: const Offset(100, 0),
        dragging: true,
      );
      final second = body('b', const Offset(160, 100));
      final third = body('c', const Offset(300, 100));
      simulation
        ..addBody(first)
        ..addBody(second)
        ..addBody(third)
        ..update(0.016);
      expect(collisions, hasLength(1));
      expect(simulation.activePairCooldownCount, 1);

      first
        ..position = const Offset(100, 100)
        ..velocity = const Offset(100, 0);
      second.position = const Offset(300, 100);
      third.position = const Offset(160, 100);
      simulation.update(0.016);

      expect(collisions, hasLength(2));
      expect(collisions.last.bodyB.id, 'c');
    });

    test('recent release expires deterministically', () {
      final released = body('a', const Offset(200, 300), recentRelease: 0.05);
      simulation.addBody(released);
      simulation.update(0.05);
      expect(released.recentReleaseTimer, 0);
    });

    test('release momentum has a dead zone and a safe velocity cap', () {
      final released = body('a', const Offset(200, 300), dragging: true);
      simulation.addBody(released);

      simulation.releaseBody(released, const Offset(50, 0));
      expect(released.velocity, Offset.zero);

      released.isDragging = true;
      simulation.releaseBody(released, const Offset(10000, 0));
      expect(released.velocity.distance, simulation.tuning.maximumReleaseSpeed);
      expect(
        released.recentReleaseTimer,
        simulation.tuning.recentReleaseDuration,
      );
    });

    test('successful and failed combinations use distinct feedback', () {
      final first = body('a', const Offset(100, 100));
      final second = body('b', const Offset(160, 100));
      simulation
        ..addBody(first)
        ..addBody(second)
        ..markCombinationFeedback(first, second, successful: true);
      expect(first.successPulseRemaining, greaterThan(0));
      expect(first.failedPulseRemaining, 0);

      simulation.markCombinationFeedback(first, second, successful: false);
      expect(first.failedPulseRemaining, greaterThan(0));
      expect(second.velocity.dx, greaterThan(0));
    });

    test('spawn and removal progress are delta-time based', () {
      final removing = body('a', const Offset(100, 100));
      removing.isRemoving = true;
      simulation.addBody(removing);

      for (var i = 0; i < 5; i++) {
        simulation.update(0.1);
      }

      expect(simulation.bodies, isEmpty);
      expect(removedBodies, ['a']);
    });

    test('high-speed edge-directed flick starts removal', () {
      final flicked = body(
        'a',
        const Offset(65, 100),
        velocity: const Offset(-2000, 0),
        recentRelease: 0.5,
      );
      simulation.addBody(flicked);
      simulation.update(0.016);
      expect(flicked.isRemoving, isTrue);
    });

    test('damping is approximately refresh-rate independent', () {
      double speedAfter(int frames) {
        final local = UniverseSimulation(screenSize: const Size(5000, 5000));
        final moving = body(
          'stable',
          const Offset(2500, 2500),
          velocity: const Offset(500, 0),
        );
        local.addBody(moving);
        for (var i = 0; i < frames; i++) {
          local.update(1 / frames);
        }
        return moving.velocity.distance;
      }

      expect(speedAfter(60), closeTo(speedAfter(120), 1.0));
    });

    test('bounds remain valid across small, phone, and tablet canvases', () {
      for (final size in const [
        Size(60, 60),
        Size(390, 844),
        Size(1024, 1366),
      ]) {
        final local = UniverseSimulation(screenSize: size);
        final moving = body('a', const Offset(-10000, 10000));
        local.addBody(moving);
        local.moveDraggedBody(moving, const Offset(10000, -10000), Offset.zero);

        expect(moving.position.dx, inInclusiveRange(0, size.width));
        expect(moving.position.dy, inInclusiveRange(0, size.height));
      }
    });
  });
}
