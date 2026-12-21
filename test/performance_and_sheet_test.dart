import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:heureka/core/widgets/sky_dismissible_sheet.dart';
import 'package:heureka/features/universe/presentation/simulation/cloud_body.dart';
import 'package:heureka/features/universe/presentation/simulation/spatial_grid.dart';
import 'package:heureka/features/universe/presentation/simulation/universe_simulation.dart';

void main() {
  group('120Hz Physics & Zero-Allocation SpatialGrid Performance', () {
    test(
      'SpatialGrid half-neighborhood sweep visits every close pair exactly once',
      () {
        final grid = SpatialGrid(cellSize: 160);
        final bodies = List<CloudBody>.generate(
          40,
          (i) => CloudBody(
            id: 'b_$i',
            atomId: 'a_$i',
            label: 'Cloud $i',
            position: Offset(40 + (i % 8) * 55.0, 60 + (i ~/ 8) * 70.0),
          ),
        );
        grid.rebuild(bodies);

        final seen = <String>{};
        var total = 0;
        grid.forEachCandidatePair((a, b) {
          expect(identical(a, b), isFalse);
          final key = a.id.compareTo(b.id) < 0
              ? '${a.id}::${b.id}'
              : '${b.id}::${a.id}';
          expect(seen.add(key), isTrue, reason: 'Duplicate pair visited: $key');
          total++;
        });
        expect(total, greaterThan(0));

        // Every pair within one cell distance MUST be visited.
        for (var i = 0; i < bodies.length; i++) {
          for (var j = i + 1; j < bodies.length; j++) {
            final dist = (bodies[i].position - bodies[j].position).distance;
            if (dist <= 150) {
              final key = bodies[i].id.compareTo(bodies[j].id) < 0
                  ? '${bodies[i].id}::${bodies[j].id}'
                  : '${bodies[j].id}::${bodies[i].id}';
              expect(
                seen.contains(key),
                isTrue,
                reason: 'Close pair missed by grid: $key (dist=$dist)',
              );
            }
          }
        }
      },
    );

    test(
      'Hardcore 40-body + 60-edge 120Hz simulation stays well under 120fps budget',
      () {
        final sim = UniverseSimulation(screenSize: const Size(430, 932));
        final positions = SpatialLayout.poissonLike(
          viewport: const Size(430, 932),
          count: 40,
          seed: 42,
        );
        for (var i = 0; i < 40; i++) {
          sim.addBody(
            CloudBody(
              id: 'cloud_$i',
              atomId: 'atom_$i',
              label: 'Idea Cloud $i',
              position: positions[i],
            ),
          );
        }
        final edges = <String>{};
        for (var i = 0; i < 40; i++) {
          edges.add('atom_$i::atom_${(i + 1) % 40}');
          if (i % 2 == 0) edges.add('atom_$i::atom_${(i + 7) % 40}');
        }
        sim.setVisibleRelationPairs(edges);
        expect(sim.resolvedEdges.length, 60);

        // Warmup JIT
        for (var f = 0; f < 30; f++) {
          sim.update(1 / 120);
        }

        // Measure 240 steps (2 full seconds at 120Hz)
        final sw = Stopwatch()..start();
        for (var f = 0; f < 240; f++) {
          sim.update(1 / 120);
        }
        sw.stop();
        final avgMsPerStep = sw.elapsedMicroseconds / 240.0 / 1000.0;
        // 120Hz frame budget is 8.33ms; physics must consume < 2.0ms even under
        // unoptimized VM test mode with 40 bodies & 60 active semantic edges.
        expect(
          avgMsPerStep,
          lessThan(2.0),
          reason:
              '40-body 120Hz step took ${avgMsPerStep.toStringAsFixed(3)}ms',
        );
      },
    );

    test('large dt on app resume smoothly advances spawn without stalling', () {
      final sim = UniverseSimulation(screenSize: const Size(430, 932));
      final cloud = CloudBody(
        id: 'a',
        atomId: 'a',
        label: 'Bioluminescence',
        position: const Offset(200, 300),
      );
      sim.addBody(cloud);
      expect(cloud.spawnProgress, 0.0);

      sim.update(0.25);
      expect(cloud.spawnProgress, greaterThan(0.0));
    });
  });

  group('SkyDismissibleSheet full-body swipe-down UX', () {
    testWidgets(
      'dismisses when swiping down from middle of body at scroll top',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var dismissed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SkyDismissibleSheet(
                scrollController: controller,
                onDismiss: () => dismissed = true,
                child: SizedBox(
                  height: 500,
                  child: SingleChildScrollView(
                    controller: controller,
                    physics: const ClampingScrollPhysics(),
                    child: const Column(
                      children: [
                        SizedBox(height: 120),
                        Text('Body Swipe Target'),
                        SizedBox(height: 900),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.drag(find.text('Body Swipe Target'), const Offset(0, 160));
        await tester.pumpAndSettle();

        expect(dismissed, isTrue);
      },
    );

    testWidgets(
      'does NOT dismiss when swiping down while scrolled mid-content',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var dismissed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SkyDismissibleSheet(
                scrollController: controller,
                onDismiss: () => dismissed = true,
                child: SizedBox(
                  height: 400,
                  child: SingleChildScrollView(
                    controller: controller,
                    physics: const ClampingScrollPhysics(),
                    child: const Column(
                      children: [
                        SizedBox(height: 300),
                        Text('Lower Content'),
                        SizedBox(height: 900),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        // Scroll down first so offset > 0
        controller.jumpTo(220);
        await tester.pump();
        expect(controller.offset, 220);

        // Pulling down now scrolls content back up without dismissing sheet
        await tester.drag(find.text('Lower Content'), const Offset(0, 150));
        await tester.pumpAndSettle();

        expect(dismissed, isFalse);
        expect(controller.offset, lessThan(220));
      },
    );

    testWidgets('springs back without dismissing on short slow drag', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SkyDismissibleSheet(
              scrollController: controller,
              onDismiss: () => dismissed = true,
              child: SizedBox(
                height: 400,
                child: SingleChildScrollView(
                  controller: controller,
                  physics: const ClampingScrollPhysics(),
                  child: const SizedBox(
                    height: 600,
                    child: Center(child: Text('Short Drag Target')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.timedDrag(
        find.text('Short Drag Target'),
        const Offset(0, 45),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();

      expect(dismissed, isFalse);
    });

    testWidgets(
      'top header drag zone dismisses even while body is scrolled mid-content',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var dismissed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SkyDismissibleSheet(
                scrollController: controller,
                onDismiss: () => dismissed = true,
                child: SizedBox(
                  height: 460,
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 52,
                        child: Center(child: Text('Header Handle')),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: controller,
                          physics: const ClampingScrollPhysics(),
                          child: const SizedBox(height: 900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        controller.jumpTo(260);
        await tester.pump();
        expect(controller.offset, 260);

        await tester.drag(find.text('Header Handle'), const Offset(0, 150));
        await tester.pumpAndSettle();

        expect(dismissed, isTrue);
      },
    );
  });
}
