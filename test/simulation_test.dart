import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heureka/features/universe/data/repositories/universe_repository_impl.dart';
import 'package:heureka/features/universe/presentation/simulation/cloud_body.dart';
import 'package:heureka/features/universe/presentation/simulation/spatial_grid.dart';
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

    test('semantic attraction is normalized by endpoint degree', () {
      simulation
        ..addBody(body('a', const Offset(100, 100)))
        ..addBody(body('b', const Offset(200, 100)))
        ..addBody(body('c', const Offset(300, 100)))
        ..setVisibleRelationPairs({'a::b', 'a::c'});

      expect(
        simulation.semanticNormalizationFor('a', 'b'),
        closeTo(1 / sqrt(2), 0.0001),
      );
      expect(
        simulation.semanticNormalizationFor('b', 'c'),
        greaterThan(simulation.semanticNormalizationFor('a', 'b')),
      );
    });

    test('distributed field avoids a single shared center target', () {
      final first = body('a', const Offset(200, 400));
      final second = body('z', const Offset(205, 400));
      simulation
        ..addBody(first)
        ..addBody(second);
      for (var index = 0; index < 240; index++) {
        simulation.update(1 / 120);
      }

      expect((first.position - second.position).distance, greaterThan(80));
    });

    test('drag wakes a sleeping body immediately', () {
      final sleeping = body('a', const Offset(200, 300))..isSleeping = true;
      simulation.addBody(sleeping);
      sleeping.isSleeping = true;

      simulation.moveDraggedBody(
        sleeping,
        const Offset(220, 320),
        const Offset(20, 20),
      );

      expect(sleeping.isSleeping, isFalse);
    });

    test('selection and relation changes wake relevant sleeping bodies', () {
      final selected = body('a', const Offset(120, 300));
      final related = body('b', const Offset(280, 300));
      simulation
        ..addBody(selected)
        ..addBody(related);
      selected.isSleeping = true;
      related.isSleeping = true;

      simulation.setSelectedAtom('a');
      expect(selected.isSleeping, isFalse);
      expect(related.isSleeping, isTrue);

      selected.isSleeping = true;
      simulation.setVisibleRelationPairs({'a::b'});
      expect(selected.isSleeping, isFalse);
      expect(related.isSleeping, isFalse);
    });
  });

  group('Spatial V2 primitives', () {
    test('Poisson-like placement is deterministic and viewport adaptive', () {
      final phone = SpatialLayout.poissonLike(
        viewport: const Size(390, 844),
        count: 12,
        seed: 42,
      );
      final repeated = SpatialLayout.poissonLike(
        viewport: const Size(390, 844),
        count: 12,
        seed: 42,
      );
      final tablet = SpatialLayout.poissonLike(
        viewport: const Size(1024, 1366),
        count: 12,
        seed: 42,
      );

      expect(phone, repeated);
      expect(
        tablet.map((point) => point.dx).reduce(max) -
            tablet.map((point) => point.dx).reduce(min),
        greaterThan(
          phone.map((point) => point.dx).reduce(max) -
              phone.map((point) => point.dx).reduce(min),
        ),
      );
    });

    test('spatial grid finds local pairs without duplicates', () {
      final first = body('a', const Offset(50, 50));
      final second = body('b', const Offset(80, 50));
      final distant = body('c', const Offset(500, 500));
      final grid = SpatialGrid(cellSize: 100)
        ..rebuild([first, second, distant]);

      final pairs = grid.candidatePairs().toList();
      expect(pairs, hasLength(1));
      expect({pairs.single.$1.id, pairs.single.$2.id}, {'a', 'b'});
      expect(grid.near(const Offset(60, 50), 50), containsAll([first, second]));
    });

    test(
      '40 unique simultaneous v2 atoms settle cleanly without overlap or hitch',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final repo = UniverseRepositoryImpl();
        final pack = await repo.loadDefaultPack();
        final fortyAtoms = pack.atoms.take(40).toList(growable: false);
        const viewport = Size(1024, 1366);
        final sim = UniverseSimulation(screenSize: viewport);
        final placements = SpatialLayout.poissonLike(
          viewport: viewport,
          count: 40,
          seed: 42,
        );
        for (var index = 0; index < fortyAtoms.length; index++) {
          final atom = fortyAtoms[index];
          sim.addBody(
            CloudBody(
              id: atom.id,
              atomId: atom.id,
              label: atom.label,
              position: placements[index],
              radius: 40 + atom.rarity.index * 3,
              categoryIndex: atom.category.index,
              rarityLevel: atom.rarity.index,
            ),
          );
        }
        sim.setVisibleRelationPairs(
          repo.visibleRelationPairs(fortyAtoms.map((a) => a.id).toSet()),
        );

        final stopwatch = Stopwatch()..start();
        for (var frame = 0; frame < 180; frame++) {
          sim.update(1 / 60);
        }
        stopwatch.stop();

        final metrics = sim.spatialMetrics;
        expect(sim.bodies, hasLength(40));
        expect(metrics.overlapCount, lessThanOrEqualTo(2));
        expect(metrics.occupancyRatio, greaterThan(0.35));
        expect(metrics.centerConcentration, lessThan(0.75));
        expect(
          stopwatch.elapsedMilliseconds,
          lessThan(500),
          reason:
              '180 frames at 40 unique bodies should stay well under budget.',
        );
      },
    );

    test(
      'safeInsets physics walls prevent clouds from intruding into top or bottom chrome',
      () {
        final sim = UniverseSimulation(
          screenSize: const Size(390, 844),
          safeInsets: const EdgeInsets.fromLTRB(0, 130, 0, 110),
        );
        final topBody = body(
          'top',
          const Offset(180, 10),
          velocity: const Offset(0, -400),
        );
        final bottomBody = body(
          'bottom',
          const Offset(260, 830),
          velocity: const Offset(0, 400),
        );
        sim
          ..addBody(topBody)
          ..addBody(bottomBody);
        for (var i = 0; i < 60; i++) {
          sim.update(1 / 60);
        }

        expect(topBody.position.dy - topBody.radius, greaterThanOrEqualTo(130));
        expect(
          bottomBody.position.dy + bottomBody.radius,
          lessThanOrEqualTo(844 - 110),
        );
      },
    );

    test(
      'beginGracefulRemoval fades out body and updates membershipVersion cleanly',
      () {
        final removed = <String>[];
        final sim = UniverseSimulation(
          screenSize: const Size(390, 844),
          onBodyRemoved: removed.add,
        );
        final target = body('fade_me', const Offset(200, 300));
        sim.addBody(target);
        final vAfterAdd = sim.membershipVersion;

        sim.beginGracefulRemoval(target.id);
        expect(target.isRemoving, isTrue);

        for (var i = 0; i < 60; i++) {
          sim.update(1 / 60);
        }

        expect(removed, ['fade_me']);
        expect(sim.bodies, isEmpty);
        expect(sim.membershipVersion, greaterThan(vAfterAdd));
      },
    );

    test(
      'horizontal wide-label bounds prevent long cloud silhouettes from clipping screen edges',
      () {
        final sim = UniverseSimulation(
          screenSize: const Size(390, 844),
          safeInsets: const EdgeInsets.fromLTRB(0, 120, 0, 100),
        );
        final wideRight = CloudBody(
          id: 'bci',
          atomId: 'bci',
          label: 'Brain-Computer Interface',
          position: const Offset(385, 300),
          velocity: const Offset(400, 0),
          radius: 46,
        );
        final wideLeft = CloudBody(
          id: 'haptic',
          atomId: 'haptic',
          label: 'Haptic Language',
          position: const Offset(5, 420),
          velocity: const Offset(-400, 0),
          radius: 43,
        );
        sim
          ..addBody(wideRight)
          ..addBody(wideLeft);
        for (var i = 0; i < 40; i++) {
          sim.update(1 / 60);
        }

        expect(
          wideRight.position.dx + wideRight.visualHalfWidth,
          lessThanOrEqualTo(390),
        );
        expect(
          wideLeft.position.dx - wideLeft.visualHalfWidth,
          greaterThanOrEqualTo(0),
        );

        // Even if a sleeping wide cloud is nudged by an overlapping neighbor,
        // pair separation must never push its visual silhouette past the screen edge.
        wideRight.isSleeping = true;
        final pusher = CloudBody(
          id: 'pusher',
          atomId: 'pusher',
          label: 'Loneliness',
          position: wideRight.position - const Offset(20, 0),
          velocity: const Offset(240, 0),
          radius: 43,
        );
        sim.addBody(pusher);
        for (var i = 0; i < 30; i++) {
          sim.update(1 / 60);
        }
        expect(
          wideRight.position.dx + wideRight.visualHalfWidth,
          lessThanOrEqualTo(390),
        );
      },
    );

    test(
      'sleeping simulation skips redundant repaint notifications while idle',
      () {
        final sim = UniverseSimulation(screenSize: const Size(390, 844));
        final resting = body('quiet', const Offset(195, 420))
          ..spawnProgress = 1.0
          ..isSleeping = true;
        sim.addBody(resting);
        resting
          ..spawnProgress = 1.0
          ..isSleeping = true;

        var notifications = 0;
        sim.addListener(() => notifications++);

        for (var i = 0; i < 60; i++) {
          sim.update(1 / 60);
        }
        expect(notifications, 0);
      },
    );
  });
}
